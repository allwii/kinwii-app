import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/kinwii_card.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/task_repository.dart';
import '../../data/repositories/week_repository.dart';
import '../../services/analytics_service.dart';
import '../../data/plan_limits.dart';
import '../../services/subscription_service.dart';
import '../journal/entry_widgets.dart';
import '../paywall/pro_widgets.dart';
import '../routines/routine_widgets.dart';
import '../tasks/task_widgets.dart';

/// Today: one page per day — Plan, Do (tasks + capture), Reflect.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayKeyProvider);
    final weekStart = Dates.weekStartKey(Dates.parse(today));
    final tasks = ref.watch(dayTasksProvider(today)).valueOrNull ?? [];
    final priorities = ref.watch(prioritiesProvider(weekStart)).valueOrNull ?? [];
    final pMap = priorityMap(priorities);
    final overdue = ref.watch(overdueTasksProvider(today)).valueOrNull ?? [];
    final day = ref.watch(dayProvider(today));
    // Captured now: WritingField also saves in dispose(), when ref can't be used.
    final journalRepo = ref.read(journalRepoProvider);
    final entries = ref.watch(dayEntriesProvider(today)).valueOrNull ?? [];
    final reflected = ref.watch(reflectedDaysProvider(weekStart)).valueOrNull ?? {};

    final focus = tasks.where((t) => t.isFocus).toList();
    final other = tasks.where((t) => !t.isFocus).toList();
    final activeFocus = focus.where((t) => t.status != TaskStatus.dropped).length;
    final isEvening = DateTime.now().hour >= 17;
    final reflectedToday = day.valueOrNull?.reflectedAt != null;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
          children: [
            _Header(today: today, weekStart: weekStart, reflected: reflected),
            const _FreePlanNote(),
            const SizedBox(height: 16),
            _WeekPriorities(weekStart: weekStart, priorities: priorities),
            if (isEvening && !reflectedToday) ...[
              const SizedBox(height: 16),
              _ReflectCard(today: today, reflected: false, prominent: true, entries: entries),
            ],
            if (overdue.isNotEmpty) ...[
              const SizedBox(height: 16),
              _OverdueCard(tasks: overdue, today: today),
            ],
            const SizedBox(height: 24),
            const SectionLabel('Plan'),
            if (day.hasValue)
              WritingField(
                key: ValueKey('intention-$today'),
                initialText: day.value?.intention ?? '',
                minLines: 1,
                hint: 'Today\'s intention (optional)',
                onSave: (t) => journalRepo.setIntention(today, t),
              ),
            const SizedBox(height: 16),
            KinwiiCard(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ListHeader(
                    title: 'Focus',
                    subtitle: '$activeFocus of ${TaskRepository.maxFocusPerDay}',
                  ),
                  if (focus.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Pick up to 3 things that move your goals forward today.',
                        style: TextStyle(color: AppColors.contentSecondary),
                      ),
                    ),
                  for (final t in focus) TaskTile(task: t, priority: priorityFor(t, pMap)),
                  if (activeFocus < TaskRepository.maxFocusPerDay)
                    _AddButton(
                      label: 'Add focus task',
                      onTap: () => showTaskSheet(context, ref, date: today, focus: true),
                    ),
                  const Divider(height: 24),
                  const _ListHeader(title: 'Other tasks'),
                  for (final t in other) TaskTile(task: t, priority: priorityFor(t, pMap)),
                  _AddButton(
                    label: 'Add task',
                    onTap: () => showTaskSheet(context, ref, date: today),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            RoutinesCard(today: today),
            const SizedBox(height: 24),
            SectionLabel('Capture',
                trailing: entries.isEmpty
                    ? null
                    : Text('${entries.length} today',
                        style: const TextStyle(fontSize: 12, color: AppColors.contentTertiary))),
            const Text(
              'Jot it down the moment it happens. It\'ll be waiting in tonight\'s reflection.',
              style: TextStyle(color: AppColors.contentSecondary, fontSize: 13),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in EntryKind.values)
                  ActionChip(
                    avatar: Icon(k.icon, size: 16, color: k.color),
                    label: Text(k.label),
                    backgroundColor: k.background,
                    side: BorderSide.none,
                    onPressed: () => showEntrySheet(context,
                        date: today, kind: k, source: EntrySource.captured),
                  ),
              ],
            ),
            if (entries.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (final e in entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: EntryCard(entry: e),
                ),
            ],
            if (!(isEvening && !reflectedToday)) ...[
              const SizedBox(height: 24),
              const SectionLabel('Reflect'),
              _ReflectCard(today: today, reflected: reflectedToday, prominent: false, entries: entries),
            ],
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.today, required this.weekStart, required this.reflected});
  final String today;
  final String weekStart;
  final Set<String> reflected;

  @override
  Widget build(BuildContext context) {
    final days = Dates.daysOfWeek(weekStart);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(Dates.longDayLabel(today), style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              Tooltip(
                message: 'Days reflected this week',
                child: Row(
                  children: [
                    for (final d in days)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(right: 5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: reflected.contains(d)
                              ? AppColors.kiwi400
                              : d == today
                                  ? AppColors.kiwi100
                                  : AppColors.borderSubtle,
                        ),
                      ),
                    const SizedBox(width: 4),
                    Text('${reflected.length} reflected',
                        style: const TextStyle(fontSize: 12, color: AppColors.contentTertiary)),
                  ],
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined, color: AppColors.contentSecondary),
          onPressed: () => context.push('/settings'),
        ),
      ],
    );
  }
}

class _WeekPriorities extends StatelessWidget {
  const _WeekPriorities({required this.weekStart, required this.priorities});
  final String weekStart;
  final List<PriorityWithGoal> priorities;

  @override
  Widget build(BuildContext context) {
    if (priorities.isEmpty) {
      return KinwiiCard(
        color: AppColors.kiwi50,
        onTap: () => context.push('/week/plan?week=$weekStart'),
        child: const Row(
          children: [
            Icon(Icons.flag_outlined, color: AppColors.kiwi600),
            SizedBox(width: 12),
            Expanded(
              child: Text('Set this week\'s priorities so today\'s focus has a direction.',
                  style: TextStyle(color: AppColors.kiwi700)),
            ),
            Icon(Icons.chevron_right, color: AppColors.kiwi600),
          ],
        ),
      );
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text('This week:',
            style: TextStyle(fontSize: 13, color: AppColors.contentSecondary)),
        for (final p in priorities)
          GestureDetector(
            onTap: () => context.go('/week'),
            child: TagChip(
              p.priority.title,
              background: p.priority.status == PriorityStatus.done
                  ? AppColors.kiwi100
                  : AppColors.kiwi50,
            ),
          ),
      ],
    );
  }
}

class _OverdueCard extends ConsumerWidget {
  const _OverdueCard({required this.tasks, required this.today});
  final List<TaskItem> tasks;
  final String today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(taskRepoProvider);
    return KinwiiCard(
      color: AppColors.surfaceAlt,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tasks.length == 1 ? '1 task left from before' : '${tasks.length} tasks left from before',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          const Text('Decide what happens to each one.',
              style: TextStyle(color: AppColors.contentSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          for (final t in tasks)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.title, style: const TextStyle(fontSize: 15)),
                        Text(
                          '${Dates.dayLabel(t.date!)}${t.carryCount > 0 ? ' · carried ${t.carryCount}×' : ''}',
                          style: TextStyle(
                            fontSize: 12,
                            color: t.carryCount >= 2 ? AppColors.mistake : AppColors.contentTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      repo.moveTo(t, today);
                      Analytics.track('task_carried');
                    },
                    child: const Text('Today'),
                  ),
                  TextButton(onPressed: () => repo.moveTo(t, null), child: const Text('Later')),
                  TextButton(
                    onPressed: () async {
                      final reason = await promptText(context,
                          title: 'Drop "${t.title}"?', hint: 'Why? (optional)', action: 'Drop');
                      if (reason != null) await repo.drop(t, reason: reason);
                    },
                    child: const Text('Drop', style: TextStyle(color: AppColors.contentSecondary)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ReflectCard extends StatelessWidget {
  const _ReflectCard({
    required this.today,
    required this.reflected,
    required this.prominent,
    required this.entries,
  });
  final String today;
  final bool reflected;
  final bool prominent;
  final List<Entry> entries;

  @override
  Widget build(BuildContext context) {
    if (reflected) {
      final counts = {
        for (final k in [EntryKind.learning, EntryKind.mistake, EntryKind.improvement, EntryKind.decision])
          k: entries.where((e) => e.kind == k).length,
      };
      return KinwiiCard(
        onTap: () => context.push('/reflect?date=$today'),
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.kiwi400),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Reflected', style: TextStyle(fontWeight: FontWeight.w600)),
                  Text(
                    counts.entries
                        .where((e) => e.value > 0)
                        .map((e) => '${e.value} ${e.value == 1 ? e.key.label.toLowerCase() : e.key.pluralLabel.toLowerCase()}')
                        .join(' · '),
                    style: const TextStyle(color: AppColors.contentSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
            const Text('Edit', style: TextStyle(color: AppColors.kiwi600)),
          ],
        ),
      );
    }
    return KinwiiCard(
      color: prominent ? AppColors.kiwi400 : Colors.white,
      onTap: () => context.push('/reflect?date=$today'),
      child: Row(
        children: [
          Icon(Icons.edit_note, color: prominent ? Colors.white : AppColors.kiwi600, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Reflect on today',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: prominent ? Colors.white : AppColors.content)),
                Text('Learnings, mistakes, what you\'ll do differently · 5 min',
                    style: TextStyle(
                        fontSize: 13,
                        color: prominent ? Colors.white : AppColors.contentSecondary)),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: prominent ? Colors.white : AppColors.contentTertiary),
        ],
      ),
    );
  }
}

class _ListHeader extends StatelessWidget {
  const _ListHeader({required this.title, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4, right: 8),
      child: Row(
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          const Spacer(),
          if (subtitle != null)
            Text(subtitle!, style: const TextStyle(fontSize: 12, color: AppColors.contentTertiary)),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.add, size: 18),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.kiwi600,
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
    );
  }
}

/// The free plan's planning days, once few are left: a quiet note, not a wall.
class _FreePlanNote extends ConsumerWidget {
  const _FreePlanNote();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(isProProvider)) return const SizedBox.shrink();
    final planned = ref.watch(plannedDayCountProvider).valueOrNull ?? 0;
    final left = PlanLimits.freePlanningDays - planned;
    if (left > 3) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Material(
        color: AppColors.kiwi50,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => showPaywall(ref, ProPlacement.todayNote),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
            child: Row(
              children: [
                const ProBadge(),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    left <= 0
                        ? 'You\'ve used your ${PlanLimits.freePlanningDays} free planning days.'
                        : left == 1
                            ? '1 free planning day left.'
                            : '$left free planning days left.',
                    style: const TextStyle(fontSize: 14, color: AppColors.kiwi700),
                  ),
                ),
                const Text('See Pro', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.kiwi600)),
                const Icon(Icons.chevron_right, size: 18, color: AppColors.kiwi600),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
