import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/kinwii_card.dart';
import '../../core/widgets/progress_bar.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/goal_repository.dart';
import '../../l10n/l10n.dart';
import '../journal/entry_widgets.dart';
import '../paywall/pro_widgets.dart';
import 'goal_sheet.dart';
import 'goals_screen.dart';

final _priorityHistoryProvider = StreamProvider.family<List<GoalWeekPriority>, int>(
    (ref, id) => ref.watch(goalRepoProvider).watchPriorityHistory(id));
final _goalEntriesProvider = StreamProvider.family<List<Entry>, int>(
    (ref, id) => ref.watch(journalRepoProvider).watchEntriesForGoal(id));

class GoalDetailScreen extends ConsumerStatefulWidget {
  const GoalDetailScreen({super.key, required this.goalId});
  final int goalId;

  @override
  ConsumerState<GoalDetailScreen> createState() => _GoalDetailScreenState();
}

class _GoalDetailScreenState extends ConsumerState<GoalDetailScreen> {
  EntryKind? _kind;

  @override
  Widget build(BuildContext context) {
    final goal = ref.watch(goalProvider(widget.goalId)).valueOrNull;
    if (goal == null) return Scaffold(appBar: AppBar());
    final l = context.l10n;

    final stats = ref.watch(goalFocusStatsProvider(goal.id)).valueOrNull;
    final history = ref.watch(_priorityHistoryProvider(goal.id)).valueOrNull ?? [];
    final entries = ref.watch(_goalEntriesProvider(goal.id)).valueOrNull ?? [];
    final filtered = _kind == null ? entries : entries.where((e) => e.kind == _kind).toList();
    final pct = stats == null || stats.total == 0 ? 0 : (stats.done * 100 / stats.total).round();
    final weeksWithPriorities = history.map((h) => h.week.weekStart).toSet();
    final weeksDone = history
        .where((h) => h.priority.status == PriorityStatus.done)
        .map((h) => h.week.weekStart)
        .toSet();

    // Group priorities by week.
    final byWeek = <String, List<Priority>>{};
    for (final h in history) {
      byWeek.putIfAbsent(h.week.weekStart, () => []).add(h.priority);
    }

    return Scaffold(
      appBar: AppBar(
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) async {
              final repo = ref.read(goalRepoProvider);
              switch (v) {
                case 'edit':
                  await showGoalSheet(context, goal: goal);
                case 'complete':
                  await repo.setStatus(goal.id, GoalStatus.completed);
                case 'archive':
                  await repo.setStatus(goal.id, GoalStatus.archived);
                case 'reactivate':
                  if (!await ensureCanAddGoal(context, ref)) return;
                  await repo.setStatus(goal.id, GoalStatus.active);
                case 'delete':
                  final ok = await confirm(context,
                      title: l.goalsDeleteTitle, message: l.goalsDeleteMessage);
                  if (!ok) return;
                  await repo.delete(goal.id);
                  if (context.mounted) context.pop();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'edit', child: Text(l.goalsMenuEdit)),
              if (goal.status == GoalStatus.active) ...[
                PopupMenuItem(value: 'complete', child: Text(l.goalsMenuComplete)),
                PopupMenuItem(value: 'archive', child: Text(l.goalsMenuArchive)),
              ] else
                PopupMenuItem(value: 'reactivate', child: Text(l.goalsMenuReactivate)),
              PopupMenuItem(
                  value: 'delete',
                  child: Text(l.goalsMenuDelete, style: const TextStyle(color: AppColors.danger))),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          Text(goal.title, style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 8),
          Text(
            goal.status == GoalStatus.active
                ? l.goalsTargetWithWeeksLeft(
                    Dates.shortDate(goal.targetDate), Dates.weeksUntil(goal.targetDate))
                : goal.status == GoalStatus.completed
                    ? l.goalsStatusCompleted
                    : l.goalsStatusArchived,
            style: const TextStyle(color: AppColors.contentTertiary),
          ),
          if (goal.why != null) ...[
            const SizedBox(height: 16),
            SectionLabel(l.goalsWhyItMatters),
            Text(goal.why!, style: const TextStyle(fontSize: 16, height: 1.5)),
          ],
          if (goal.successCriteria != null) ...[
            const SizedBox(height: 16),
            SectionLabel(l.goalsSuccessLooksLike),
            Text(goal.successCriteria!, style: const TextStyle(fontSize: 16, height: 1.5)),
          ],
          const SizedBox(height: 20),
          KinwiiCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: _Metric('${weeksWithPriorities.length}', l.goalsMetricWeeksWorked)),
                    Expanded(child: _Metric('${weeksDone.length}', l.goalsMetricWeeksWithWin)),
                    Expanded(child: _Metric(l.goalsMetricPercent(pct), l.goalsMetricFocusDone)),
                  ],
                ),
                const SizedBox(height: 12),
                ProgressBar(percent: pct),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionLabel(l.goalsLessonsHeader(entries.length)),
          Text(l.goalsLessonsSubtitle,
              style: const TextStyle(color: AppColors.contentSecondary, fontSize: 13)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(l.goalsFilterAll),
                selected: _kind == null,
                onSelected: (_) => setState(() => _kind = null),
              ),
              for (final k in [EntryKind.learning, EntryKind.mistake, EntryKind.improvement, EntryKind.decision])
                KindChip(k, selected: _kind == k, onTap: () => setState(() => _kind = _kind == k ? null : k)),
            ],
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            Text(l.goalsLessonsEmpty,
                style: const TextStyle(color: AppColors.contentTertiary)),
          for (final e in filtered)
            Padding(padding: const EdgeInsets.only(bottom: 8), child: EntryCard(entry: e, showDate: true)),
          const SizedBox(height: 24),
          SectionLabel(l.goalsWeeklyPriorities),
          if (byWeek.isEmpty)
            Text(l.goalsNoWeeklyPriorities, style: const TextStyle(color: AppColors.contentTertiary)),
          for (final week in byWeek.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Text(Dates.weekLabel(week.key),
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ),
            for (final p in week.value)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(
                      p.status == PriorityStatus.done ? Icons.check_circle : Icons.radio_button_unchecked,
                      size: 16,
                      color: p.status == PriorityStatus.done ? AppColors.kiwi400 : AppColors.contentTertiary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(p.title)),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        Text(label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppColors.contentSecondary)),
      ],
    );
  }
}
