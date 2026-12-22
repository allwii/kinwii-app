import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/plan_limits.dart';
import '../../data/providers.dart';
import '../../data/repositories/settings_repository.dart';
import '../../l10n/l10n.dart';
import '../../services/analytics_service.dart';
import '../../services/subscription_service.dart';
import '../paywall/pro_widgets.dart';

const _appStoreUrl = 'https://apps.apple.com/us/app/kinwii-focus-goal-planner/id6762843003';
const _playStoreUrl = 'https://play.google.com/store/apps/details?id=com.allvii.kinwii';
const _feedbackEmail = 'kelvin@kinwii.com';

/// How the app behaves, what it is, and the Pro subscription. Laid out like
/// iOS's own Settings: grouped sections, each row led by a tinted icon tile.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> with WidgetsBindingObserver {
  /// What the OS says about Kinwii's notifications: null until known.
  bool? _notificationsAllowed;
  bool _canLock = false;
  bool _restoring = false;
  String _version = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _readNotificationStatus();
    ref.read(lockServiceProvider).isSupported().then((v) {
      if (mounted) setState(() => _canLock = v);
    });
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _version = '${info.version} (${info.buildNumber})');
    });
    ref.read(proStatusProvider.notifier).refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the system Settings app, where notifications may have changed.
    if (state == AppLifecycleState.resumed) _readNotificationStatus();
  }

  Future<void> _readNotificationStatus() async {
    final allowed = await ref.read(notificationServiceProvider).isPermitted();
    if (mounted) setState(() => _notificationsAllowed = allowed);
  }

  Future<void> _update(AppSettings Function(AppSettings) change) async {
    final repo = ref.read(settingsRepoProvider);
    await repo.update(change);
    await ref.read(notificationServiceProvider).apply(await repo.load());
  }

  /// Turned on before the OS has been asked, it asks; once the OS says no,
  /// only the system Settings app can say yes.
  Future<void> _setReminder(bool on, AppSettings Function(AppSettings) change) async {
    if (on && _notificationsAllowed != true) {
      final granted = await ref.read(notificationServiceProvider).requestPermission();
      Analytics.track('notif_permission_result', {'granted': granted, 'where': 'settings'});
      await _readNotificationStatus();
      if (!granted) {
        if (mounted) showSnack(context, context.l10n.settingsNotificationsDenied);
        return;
      }
    }
    await _update((s) => change(s).copyWith(remindersConfigured: true));
  }

  Future<void> _pickTime(Reminder r, AppSettings Function(AppSettings, Reminder) apply) async {
    final t = await showTimePicker(context: context, initialTime: r.time);
    if (t != null) await _setReminder(true, (s) => apply(s, r.copyWith(time: t, enabled: true)));
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider).valueOrNull ?? const AppSettings();
    final pro = ref.watch(proStatusProvider);
    final aiAvailable = ref.watch(aiServiceProvider).isAvailable();
    final remindersOn = s.remindersConfigured && _notificationsAllowed != false;
    final l = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: Text(l.settingsTitle),
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
            sliver: SliverList.list(
              children: [
                // --- Pro ---
                if (pro.isPro)
                  ProMemberCard(status: pro)
                else ...[
                  ProUpsellCard(onTap: () => showPaywall(ref, ProPlacement.settingsUpgrade)),
                  const SizedBox(height: 10),
                  _purchaseLinks(),
                ],
                if (testingTools) _testingSection(pro),

                // --- Reminders ---
                _Section(
                  header: l.settingsReminders,
                  footer: _notificationsAllowed == false
                      ? _FooterWithAction(
                          text: l.settingsNotificationsOff,
                          action: l.settingsOpenSettings,
                          onTap: () => launchUrl(Uri.parse('app-settings:')),
                        )
                      : _FooterText(l.settingsRemindersFooter),
                  children: [
                    _ReminderRow(
                      title: l.settingsReminderPlan,
                      icon: Icons.wb_sunny,
                      tint: const Color(0xFFD97706),
                      reminder: s.morning,
                      on: remindersOn && s.morning.enabled,
                      onToggle: (v) => _setReminder(v, (x) => x.copyWith(morning: x.morning.copyWith(enabled: v))),
                      onTime: () => _pickTime(s.morning, (x, r) => x.copyWith(morning: r)),
                    ),
                    _ReminderRow(
                      title: l.settingsReminderEvening,
                      icon: Icons.nightlight_round,
                      tint: const Color(0xFF6366F1),
                      reminder: s.evening,
                      on: remindersOn && s.evening.enabled,
                      onToggle: (v) => _setReminder(v, (x) => x.copyWith(evening: x.evening.copyWith(enabled: v))),
                      onTime: () => _pickTime(s.evening, (x, r) => x.copyWith(evening: r)),
                    ),
                    _ReminderRow(
                      title: l.settingsReminderWeekly,
                      subtitle: l.settingsReminderWeeklyDay,
                      icon: Icons.auto_stories,
                      tint: AppColors.kiwi500,
                      reminder: s.weekly,
                      on: remindersOn && s.weekly.enabled,
                      onToggle: (v) => _setReminder(v, (x) => x.copyWith(weekly: x.weekly.copyWith(enabled: v))),
                      onTime: () => _pickTime(s.weekly, (x, r) => x.copyWith(weekly: r)),
                    ),
                  ],
                ),

                // --- Reflection ---
                _Section(
                  header: l.settingsReflection,
                  footer: _FooterText(l.settingsReflectionFooter),
                  children: [
                    _Row(
                      icon: Icons.edit_note,
                      tint: const Color(0xFF0284C7),
                      title: l.settingsReflectionStyle,
                      value: s.reflectionMode == ReflectionMode.prompts
                          ? l.settingsReflectionStylePrompts
                          : l.settingsReflectionStyleFree,
                      onTap: () => _pickReflectionMode(s.reflectionMode),
                    ),
                    _Row(
                      icon: Icons.format_quote,
                      tint: const Color(0xFF7C3AED),
                      title: l.settingsReflectionPrompts,
                      badge: pro.isPro ? null : const ProBadge(),
                      onTap: () => pro.isPro ? _editPrompts(s) : showPaywall(ref, ProPlacement.customPrompts),
                    ),
                  ],
                ),

                // --- Privacy ---
                FutureBuilder<bool>(
                  future: aiAvailable,
                  builder: (context, snap) {
                    final ai = snap.data == true;
                    return _Section(
                      header: l.settingsPrivacy,
                      // Whole sentences, joined: each stands on its own in any language.
                      footer: _FooterText([
                        _canLock
                            ? (Platform.isIOS ? l.settingsPrivacyLockOn : l.settingsPrivacyLockOnAndroid)
                            : l.settingsPrivacyLockUnavailable,
                        if (ai) l.settingsPrivacyAi,
                        l.settingsPrivacyUsage,
                      ].join(' ')),
                      children: [
                        _SwitchRow(
                          icon: Icons.face,
                          tint: const Color(0xFF16A34A),
                          title: Platform.isIOS ? l.settingsLockFaceId : l.settingsLockAndroid,
                          value: s.lockEnabled && _canLock,
                          onChanged: _canLock ? _setLock : null,
                        ),
                        _SwitchRow(
                          icon: Icons.auto_awesome,
                          tint: const Color(0xFF9333EA),
                          title: l.settingsOnDeviceAi,
                          subtitle: ai ? null : l.settingsAiUnavailable,
                          value: s.aiEnabled && ai,
                          onChanged: ai ? (v) => _update((x) => x.copyWith(aiEnabled: v)) : null,
                        ),
                        _SwitchRow(
                          icon: Icons.bar_chart,
                          tint: const Color(0xFF2563EB),
                          title: l.settingsShareUsage,
                          value: s.analyticsEnabled,
                          onChanged: (v) async {
                            await _update((x) => x.copyWith(analyticsEnabled: v));
                            await Analytics.setEnabled(v);
                          },
                        ),
                      ],
                    );
                  },
                ),

                // --- Data ---
                _Section(
                  header: l.settingsYourData,
                  footer: _FooterText(l.settingsDataFooter),
                  children: [
                    _Row(
                      icon: Icons.ios_share,
                      tint: const Color(0xFF0D9488),
                      title: l.settingsExport,
                      onTap: _export,
                    ),
                    _Row(
                      icon: Icons.download,
                      tint: const Color(0xFF64748B),
                      title: l.settingsImport,
                      onTap: () => importBackup(context, ref),
                    ),
                  ],
                ),

                // --- Support ---
                _Section(
                  header: l.settingsSupport,
                  children: [
                    _Row(icon: Icons.mail, tint: AppColors.kiwi500, title: l.settingsSendFeedback, onTap: _sendFeedback),
                    _Row(
                      icon: Icons.star,
                      tint: const Color(0xFFEA580C),
                      title: l.settingsRate,
                      external: true,
                      onTap: () => launchUrl(
                          Uri.parse(Platform.isIOS ? '$_appStoreUrl?action=write-review' : _playStoreUrl),
                          mode: LaunchMode.externalApplication),
                    ),
                    _Row(
                      icon: Icons.ios_share,
                      tint: const Color(0xFFDB2777),
                      title: l.settingsShare,
                      onTap: () => SharePlus.instance.share(ShareParams(
                          text: '${l.settingsShareText}\n${Platform.isIOS ? _appStoreUrl : _playStoreUrl}')),
                    ),
                  ],
                ),

                // --- About ---
                _Section(
                  header: l.settingsAbout,
                  children: [
                    _Row(
                      icon: Icons.description,
                      tint: const Color(0xFF64748B),
                      title: l.settingsTerms,
                      external: true,
                      onTap: () => launchUrl(Uri.parse(termsUrl)),
                    ),
                    _Row(
                      icon: Icons.back_hand,
                      tint: const Color(0xFF64748B),
                      title: l.settingsPrivacyPolicy,
                      external: true,
                      onTap: () => launchUrl(Uri.parse(privacyUrl)),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Center(
                  child: Column(
                    children: [
                      SelectableText('Kinwii $_version',
                          style: const TextStyle(fontSize: 13, color: AppColors.contentTertiary)),
                      const SizedBox(height: 4),
                      Text(l.settingsFooterTagline,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13, color: AppColors.contentTertiary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Restore and Redeem, small, under the offer, with the free plan's usage.
  Widget _purchaseLinks() {
    final planned = ref.watch(plannedDayCountProvider).valueOrNull ?? 0;
    final left = (PlanLimits.freePlanningDays - planned).clamp(0, PlanLimits.freePlanningDays);
    final l = context.l10n;
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton(
              onPressed: _restoring ? null : _restore,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_restoring) ...[
                    const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 1.5)),
                    const SizedBox(width: 6),
                  ],
                  Text(l.settingsRestorePurchases, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            if (Platform.isIOS) ...[
              const Text('·', style: TextStyle(color: AppColors.contentTertiary)),
              TextButton(
                onPressed: () => ref.read(proStatusProvider.notifier).redeemCode(),
                child: Text(l.settingsRedeemCode, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              ),
            ],
          ],
        ),
        Text(
          left == 0
              ? l.settingsFreeDaysUsed(PlanLimits.freePlanningDays)
              : l.settingsFreeDaysLeft(left, PlanLimits.freePlanningDays),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AppColors.contentTertiary),
        ),
      ],
    );
  }

  Widget _testingSection(ProStatus pro) => _Section(
        header: context.l10n.settingsTesting,
        footer: _FooterText(context.l10n.settingsTestingFooter),
        children: [
          _SwitchRow(
            icon: Icons.bug_report,
            tint: const Color(0xFF64748B),
            title: context.l10n.settingsTestingUnlock,
            value: pro.testingUnlock,
            onChanged: (v) => ref.read(proStatusProvider.notifier).setTestingUnlock(v),
          ),
        ],
      );

  Future<void> _restore() async {
    setState(() => _restoring = true);
    try {
      final found = await ref.read(proStatusProvider.notifier).restore();
      if (mounted) showSnack(context, found ? context.l10n.settingsProRestored : context.l10n.settingsProNotFound);
    } catch (_) {
      if (mounted) showSnack(context, context.l10n.settingsRestoreFailed);
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  /// Turning the lock off takes Face ID too; otherwise whoever holds the
  /// phone could switch it off and look.
  Future<void> _setLock(bool on) async {
    if (!await ref.read(lockServiceProvider).authenticate()) return;
    await _update((x) => x.copyWith(lockEnabled: on));
  }

  Future<void> _pickReflectionMode(ReflectionMode current) async {
    final l = context.l10n;
    final picked = await showKinwiiSheet<ReflectionMode>(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.settingsReflectionStyle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final (mode, title, detail) in [
            (ReflectionMode.prompts, l.settingsStylePromptsTitle, l.settingsStylePromptsDetail),
            (ReflectionMode.freeWrite, l.settingsStyleFreeTitle, l.settingsStyleFreeDetail),
          ])
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(mode == current ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: mode == current ? AppColors.kiwi500 : AppColors.contentTertiary),
              title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(detail),
              onTap: () => Navigator.pop(context, mode),
            ),
        ],
      ),
    );
    if (picked != null) await _update((x) => x.copyWith(reflectionMode: picked));
  }

  /// A new email to support, with what helps answer it already in it.
  Future<void> _sendFeedback() async {
    final uri = Uri(
      scheme: 'mailto',
      path: _feedbackEmail,
      query: _encodeQuery({
        'subject': 'Kinwii feedback',
        'body': '\n\n\n—\nKinwii $_version · ${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
      }),
    );
    if (!await launchUrl(uri) && mounted) {
      showSnack(context, context.l10n.settingsNoMailApp(_feedbackEmail));
    }
  }

  static String _encodeQuery(Map<String, String> params) => params.entries
      .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
      .join('&');

  Future<void> _export() async {
    try {
      final file = await ref.read(backupServiceProvider).exportToFile();
      Analytics.track('data_exported');
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], subject: L10n.current.settingsBackupSubject));
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.settingsExportFailed('$e'));
    }
  }

  Future<void> _editPrompts(AppSettings s) async {
    final l = context.l10n;
    final controllers = [for (final p in s.prompts) TextEditingController(text: p)];
    final saved = await showKinwiiSheet<bool>(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.settingsReflectionPrompts, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(l.settingsPromptsIntro,
              style: const TextStyle(color: AppColors.contentSecondary)),
          const SizedBox(height: 16),
          for (final c in controllers) ...[
            TextField(controller: c, textCapitalization: TextCapitalization.sentences),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              TextButton(
                onPressed: () {
                  for (var i = 0; i < defaultPrompts.length; i++) {
                    controllers[i].text = defaultPrompts[i];
                  }
                },
                child: Text(l.settingsReset),
              ),
              const Spacer(),
              ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text(l.settingsSave)),
            ],
          ),
        ],
      ),
    );
    if (saved == true) {
      final prompts = [
        for (var i = 0; i < defaultPrompts.length; i++)
          controllers[i].text.trim().isEmpty ? defaultPrompts[i] : controllers[i].text.trim()
      ];
      await _update((x) => x.copyWith(prompts: prompts));
    }
  }
}

/// Pick a backup file and replace all data with it. Also used by onboarding.
Future<bool> importBackup(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final ok = await confirm(context,
      title: l.settingsImportTitle,
      message: l.settingsImportMessage,
      action: l.settingsImportAction,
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
    if (context.mounted) showSnack(context, l.settingsImported);
    return true;
  } on FormatException catch (e) {
    if (context.mounted) showSnack(context, e.message);
  } catch (e) {
    if (context.mounted) showSnack(context, l.settingsImportFailed('$e'));
  }
  return false;
}

// --- Grouped list parts ---

class _Section extends StatelessWidget {
  const _Section({required this.header, required this.children, this.footer});
  final String header;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 8),
            child: Text(L10n.upper(header),
                style: const TextStyle(
                    fontSize: 12, letterSpacing: 0.6, fontWeight: FontWeight.w500, color: AppColors.contentSecondary)),
          ),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) const Divider(height: 1, thickness: 0.5, indent: 58, color: AppColors.borderSubtle),
                  children[i],
                ],
              ],
            ),
          ),
          if (footer != null) Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: footer),
        ],
      ),
    );
  }
}

class _FooterText extends StatelessWidget {
  const _FooterText(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.contentSecondary));
}

class _FooterWithAction extends StatelessWidget {
  const _FooterWithAction({required this.text, required this.action, required this.onTap});
  final String text;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FooterText(text),
          GestureDetector(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(action,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.kiwi600)),
            ),
          ),
        ],
      );
}

/// The icon on a tinted tile that starts every row, as in iOS's Settings.
class _IconTile extends StatelessWidget {
  const _IconTile(this.icon, this.tint);
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) => Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, size: 18, color: Colors.white),
      );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.tint,
    required this.title,
    this.value,
    this.badge,
    this.external = false,
    this.onTap,
  });
  final IconData icon;
  final Color tint;
  final String title;
  final String? value;
  final Widget? badge;

  /// Opens outside the app, so it says so.
  final bool external;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            _IconTile(icon, tint),
            const SizedBox(width: 14),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(title,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, color: AppColors.content)),
                  ),
                  if (badge != null) ...[const SizedBox(width: 8), badge!],
                ],
              ),
            ),
            if (value != null)
              Padding(
                padding: const EdgeInsets.only(left: 8, right: 6),
                child: Text(value!, style: const TextStyle(fontSize: 16, color: AppColors.contentTertiary)),
              ),
            Icon(external ? Icons.north_east : Icons.chevron_right,
                size: external ? 16 : 20, color: AppColors.contentTertiary),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.tint,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });
  final IconData icon;
  final Color tint;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 7, 10, 7),
      child: Row(
        children: [
          _IconTile(icon, tint),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 16, color: onChanged == null ? AppColors.contentTertiary : AppColors.content)),
                if (subtitle != null)
                  Text(subtitle!, style: const TextStyle(fontSize: 12, color: AppColors.contentTertiary)),
              ],
            ),
          ),
          _PlatformSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    required this.title,
    required this.icon,
    required this.tint,
    required this.reminder,
    required this.on,
    required this.onToggle,
    required this.onTime,
    this.subtitle,
  });
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color tint;
  final Reminder reminder;
  final bool on;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTime;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 7, 10, 7),
      child: Row(
        children: [
          _IconTile(icon, tint),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16)),
                if (subtitle != null)
                  Text(subtitle!, style: const TextStyle(fontSize: 12, color: AppColors.contentTertiary)),
              ],
            ),
          ),
          GestureDetector(
            onTap: onTime,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(8)),
              child: Text(reminder.time.format(context),
                  style: TextStyle(fontSize: 15, color: on ? AppColors.content : AppColors.contentTertiary)),
            ),
          ),
          const SizedBox(width: 6),
          _PlatformSwitch(value: on, onChanged: onToggle),
        ],
      ),
    );
  }
}

/// CupertinoSwitch on iOS, Material elsewhere. Not Switch.adaptive: its
/// Cupertino painting throws when the value changes without a tap (e.g. once
/// AI availability or notification permission is known).
class _PlatformSwitch extends StatelessWidget {
  const _PlatformSwitch({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => Platform.isIOS
      ? CupertinoSwitch(value: value, onChanged: onChanged, activeTrackColor: AppColors.kiwi400)
      : Switch(value: value, onChanged: onChanged, activeTrackColor: AppColors.kiwi400);
}
