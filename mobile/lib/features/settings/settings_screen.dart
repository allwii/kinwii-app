import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/kinwii_card.dart';
import '../../data/providers.dart';
import '../../data/repositories/settings_repository.dart';
import '../../services/analytics_service.dart';
import '../../services/subscription_service.dart';

const _appStoreUrl = 'https://apps.apple.com/us/app/kinwii-focus-goal-planner/id6762843003';
const _playStoreUrl = 'https://play.google.com/store/apps/details?id=com.allvii.kinwii';
const _feedbackEmail = 'kelvin@kinwii.com';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _update(WidgetRef ref, AppSettings Function(AppSettings) change) async {
    final repo = ref.read(settingsRepoProvider);
    await repo.update(change);
    await ref.read(notificationServiceProvider).apply(await repo.load());
  }

  Future<void> _pickTime(BuildContext context, WidgetRef ref, Reminder r,
      AppSettings Function(AppSettings, Reminder) apply) async {
    final t = await showTimePicker(context: context, initialTime: r.time);
    if (t != null) await _update(ref, (s) => apply(s, r.copyWith(time: t, enabled: true)));
  }

  Future<void> _setReminder(BuildContext context, WidgetRef ref, bool enabled,
      AppSettings Function(AppSettings) change) async {
    if (enabled) {
      final granted = await ref.read(notificationServiceProvider).requestPermission();
      Analytics.track('notif_permission_result', {'granted': granted, 'where': 'settings'});
      if (!granted && context.mounted) {
        showSnack(context, 'Notifications are off for Kinwii. Turn them on in system Settings.');
      }
    }
    await _update(ref, (s) => change(s).copyWith(remindersConfigured: true));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider).valueOrNull ?? const AppSettings();
    final isPro = ref.watch(isProProvider);
    final aiAvailable = ref.watch(aiServiceProvider).isAvailable();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          KinwiiCard(
            color: isPro ? AppColors.kiwi50 : Colors.white,
            onTap: isPro ? null : () => context.push('/pro?trigger=settings'),
            child: Row(
              children: [
                Icon(isPro ? Icons.workspace_premium : Icons.workspace_premium_outlined,
                    color: AppColors.kiwi600),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(isPro ? 'Kinwii Pro' : 'Upgrade to Pro',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                if (!isPro) const Icon(Icons.chevron_right, color: AppColors.contentTertiary),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionLabel('Reminders'),
          _ReminderRow(
            title: 'Plan your day',
            reminder: s.morning,
            active: s.remindersConfigured,
            onToggle: (v) => _setReminder(context, ref, v,
                (x) => x.copyWith(morning: x.morning.copyWith(enabled: v))),
            onTime: () => _pickTime(context, ref, s.morning, (x, r) => x.copyWith(morning: r)),
          ),
          _ReminderRow(
            title: 'Evening reflection',
            reminder: s.evening,
            active: s.remindersConfigured,
            onToggle: (v) => _setReminder(context, ref, v,
                (x) => x.copyWith(evening: x.evening.copyWith(enabled: v))),
            onTime: () => _pickTime(context, ref, s.evening, (x, r) => x.copyWith(evening: r)),
          ),
          _ReminderRow(
            title: 'Weekly review (Sunday)',
            reminder: s.weekly,
            active: s.remindersConfigured,
            onToggle: (v) => _setReminder(context, ref, v,
                (x) => x.copyWith(weekly: x.weekly.copyWith(enabled: v))),
            onTime: () => _pickTime(context, ref, s.weekly, (x, r) => x.copyWith(weekly: r)),
          ),
          const SizedBox(height: 24),
          const SectionLabel('Reflection'),
          SegmentedButton<ReflectionMode>(
            segments: const [
              ButtonSegment(value: ReflectionMode.prompts, label: Text('Answer prompts')),
              ButtonSegment(value: ReflectionMode.freeWrite, label: Text('Write freely')),
            ],
            selected: {s.reflectionMode},
            onSelectionChanged: (v) => _update(ref, (x) => x.copyWith(reflectionMode: v.first)),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Reflection prompts'),
            subtitle: Text(isPro ? 'Write your own questions' : 'Pro: write your own questions'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => isPro
                ? _editPrompts(context, ref, s)
                : context.push('/pro?trigger=custom_prompts'),
          ),
          const SizedBox(height: 16),
          const SectionLabel('Privacy'),
          FutureBuilder(
            future: ref.read(lockServiceProvider).isSupported(),
            builder: (context, snap) => SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Lock with Face ID'),
              subtitle: const Text('Ask for Face ID or your passcode to open Kinwii'),
              value: s.lockEnabled,
              onChanged: snap.data == true
                  ? (v) async {
                      if (v && !await ref.read(lockServiceProvider).authenticate()) return;
                      await _update(ref, (x) => x.copyWith(lockEnabled: v));
                    }
                  : null,
            ),
          ),
          FutureBuilder(
            future: aiAvailable,
            builder: (context, snap) => SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('On-device AI'),
              subtitle: Text(snap.data == true
                  ? 'Runs on this phone. Nothing is sent anywhere.'
                  : 'Not available on this device. Kinwii uses simple suggestions instead.'),
              value: s.aiEnabled && snap.data == true,
              onChanged: snap.data == true ? (v) => _update(ref, (x) => x.copyWith(aiEnabled: v)) : null,
            ),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Share anonymous usage'),
            subtitle: const Text('Which screens are used, never what you write'),
            value: s.analyticsEnabled,
            onChanged: (v) async {
              await _update(ref, (x) => x.copyWith(analyticsEnabled: v));
              await Analytics.setEnabled(v);
            },
          ),
          const SizedBox(height: 16),
          const SectionLabel('Your data'),
          const Text(
            'Everything you write stays on this phone. It\'s included in your iCloud / Google device backup. Export a copy any time.',
            style: TextStyle(color: AppColors.contentSecondary, fontSize: 13, height: 1.5),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.ios_share),
            title: const Text('Export my data'),
            onTap: () => _export(context, ref),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.download_outlined),
            title: const Text('Import from backup'),
            onTap: () => importBackup(context, ref),
          ),
          const SizedBox(height: 16),
          const SectionLabel('Kinwii'),
          if (!isPro)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.restore),
              title: const Text('Restore purchases'),
              onTap: () async {
                try {
                  final ok = await ref.read(isProProvider.notifier).restore();
                  if (context.mounted) {
                    showSnack(context, ok ? 'Pro restored.' : 'No purchases found.');
                  }
                } catch (_) {
                  if (context.mounted) showSnack(context, 'Could not restore purchases.');
                }
              },
            ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.mail_outline),
            title: const Text('Send feedback'),
            onTap: () => launchUrl(Uri(
                scheme: 'mailto',
                path: _feedbackEmail,
                queryParameters: {'subject': 'Kinwii feedback'})),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.star_outline),
            title: const Text('Rate Kinwii'),
            onTap: () => launchUrl(
                Uri.parse(Platform.isIOS ? '$_appStoreUrl?action=write-review' : _playStoreUrl),
                mode: LaunchMode.externalApplication),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.share_outlined),
            title: const Text('Share Kinwii'),
            onTap: () => SharePlus.instance.share(ShareParams(
                text: 'Kinwii: plan your week, focus your day, learn from every day.\n'
                    '${Platform.isIOS ? _appStoreUrl : _playStoreUrl}')),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy policy'),
            onTap: () => launchUrl(Uri.parse('https://kinwii.com/privacy')),
          ),
        ],
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    try {
      final file = await ref.read(backupServiceProvider).exportToFile();
      Analytics.track('data_exported');
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], subject: 'Kinwii backup'));
    } catch (e) {
      if (context.mounted) showSnack(context, 'Export failed: $e');
    }
  }

  Future<void> _editPrompts(BuildContext context, WidgetRef ref, AppSettings s) async {
    final controllers = [for (final p in s.prompts) TextEditingController(text: p)];
    final saved = await showKinwiiSheet<bool>(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Reflection prompts', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          const Text('Learning, mistake and improvement: the three questions you answer each evening.',
              style: TextStyle(color: AppColors.contentSecondary)),
          const SizedBox(height: 16),
          for (final c in controllers) ...[
            TextField(controller: c, textCapitalization: TextCapitalization.sentences),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              TextButton(
                onPressed: () {
                  for (var i = 0; i < 3; i++) {
                    controllers[i].text = defaultPrompts[i];
                  }
                },
                child: const Text('Reset'),
              ),
              const Spacer(),
              ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
            ],
          ),
        ],
      ),
    );
    if (saved == true) {
      final prompts = [
        for (var i = 0; i < 3; i++)
          controllers[i].text.trim().isEmpty ? defaultPrompts[i] : controllers[i].text.trim()
      ];
      await _update(ref, (x) => x.copyWith(prompts: prompts));
    }
  }
}

/// Pick a backup file and replace all data with it. Also used by onboarding.
Future<bool> importBackup(BuildContext context, WidgetRef ref) async {
  final ok = await confirm(context,
      title: 'Import a backup?',
      message: 'This replaces everything currently in Kinwii with the backup\'s contents.',
      action: 'Choose file',
      destructive: false);
  if (!ok) return false;
  try {
    final result = await FilePicker.pickFiles(type: FileType.any, withData: true);
    final bytes = result?.files.single.bytes;
    if (bytes == null) return false;
    await ref.read(backupServiceProvider).importJson(utf8.decode(bytes));
    final settings = await ref.read(settingsRepoProvider).load();
    await ref.read(notificationServiceProvider).apply(settings);
    Analytics.track('data_imported');
    if (context.mounted) showSnack(context, 'Backup imported.');
    return true;
  } on FormatException catch (e) {
    if (context.mounted) showSnack(context, e.message);
  } catch (e) {
    if (context.mounted) showSnack(context, 'Import failed: $e');
  }
  return false;
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    required this.title,
    required this.reminder,
    required this.active,
    required this.onToggle,
    required this.onTime,
  });
  final String title;
  final Reminder reminder;
  final bool active;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTime;

  @override
  Widget build(BuildContext context) {
    final on = active && reminder.enabled;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: GestureDetector(
        onTap: onTime,
        child: Text(reminder.time.format(context),
            style: TextStyle(color: on ? AppColors.kiwi600 : AppColors.contentTertiary)),
      ),
      trailing: Switch.adaptive(value: on, onChanged: onToggle),
    );
  }
}
