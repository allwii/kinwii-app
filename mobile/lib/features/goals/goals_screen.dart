import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/kinwii_card.dart';
import '../../core/widgets/progress_bar.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';
import 'goal_sheet.dart';

final goalFocusStatsProvider = StreamProvider.family<({int done, int total}), int>((ref, id) =>
    ref.watch(goalRepoProvider).watchFocusStats(id, ref.watch(todayKeyProvider)));

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeGoalsProvider);
    final inactive = ref.watch(inactiveGoalsProvider).valueOrNull ?? [];
    final l = context.l10n;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: active.when(
          loading: () => const SizedBox.shrink(),
          error: (e, _) => Center(child: Text('$e')),
          data: (goals) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
            children: [
              Row(
                children: [
                  Expanded(child: Text(l.goalsTitle, style: Theme.of(context).textTheme.headlineLarge)),
                  IconButton(
                    onPressed: () => startNewGoal(context, ref),
                    icon: const Icon(Icons.add_circle_outline, color: AppColors.kiwi600),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(l.goalsSubtitle,
                  style: const TextStyle(color: AppColors.contentSecondary)),
              const SizedBox(height: 20),
              if (goals.isEmpty)
                EmptyState(
                  message: l.goalsEmpty,
                  actionLabel: l.goalsAddGoal,
                  onAction: () => startNewGoal(context, ref),
                ),
              for (final g in goals)
                Padding(padding: const EdgeInsets.only(bottom: 12), child: _GoalCard(goal: g)),
              if (inactive.isNotEmpty) ...[
                const SizedBox(height: 16),
                SectionLabel(l.goalsCompletedArchived),
                for (final g in inactive)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      g.status == GoalStatus.completed ? Icons.emoji_events_outlined : Icons.archive_outlined,
                      color: AppColors.contentTertiary,
                    ),
                    title: Text(g.title),
                    subtitle: Text(g.status == GoalStatus.completed ? l.goalsStatusCompleted : l.goalsStatusArchived),
                    onTap: () => context.push('/goals/${g.id}'),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalCard extends ConsumerWidget {
  const _GoalCard({required this.goal});
  final Goal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(goalFocusStatsProvider(goal.id)).valueOrNull;
    final weekStart = Dates.weekStartKey(Dates.parse(ref.watch(todayKeyProvider)));
    final priorities = (ref.watch(prioritiesProvider(weekStart)).valueOrNull ?? [])
        .where((p) => p.priority.goalId == goal.id)
        .toList();
    final weeksLeft = Dates.weeksUntil(goal.targetDate);
    final pct = stats == null || stats.total == 0 ? 0 : (stats.done * 100 / stats.total).round();
    final l = context.l10n;

    return KinwiiCard(
      onTap: () => context.push('/goals/${goal.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(goal.title, style: Theme.of(context).textTheme.titleLarge),
          if (goal.why != null) ...[
            const SizedBox(height: 4),
            Text(goal.why!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.contentSecondary)),
          ],
          const SizedBox(height: 12),
          // Wraps onto two lines when translations are long.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text(
                weeksLeft > 0 ? l.goalsWeeksLeft(weeksLeft) : l.goalsTargetPassed,
                style: TextStyle(
                    fontSize: 12,
                    color: weeksLeft > 0 ? AppColors.contentTertiary : AppColors.mistake),
              ),
              if (stats != null && stats.total > 0)
                Text(l.goalsFocusTasksDone(pct),
                    style: const TextStyle(fontSize: 12, color: AppColors.contentTertiary)),
            ],
          ),
          const SizedBox(height: 6),
          ProgressBar(percent: pct),
          const SizedBox(height: 12),
          if (priorities.isEmpty)
            Text(l.goalsNoPriorityThisWeek,
                style: const TextStyle(fontSize: 13, color: AppColors.contentTertiary))
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final p in priorities) TagChip(p.priority.title)],
            ),
        ],
      ),
    );
  }
}
