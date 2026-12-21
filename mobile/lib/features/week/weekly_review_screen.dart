import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/kinwii_card.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/week_repository.dart';
import '../../services/ai_service.dart';
import '../../services/analytics_service.dart';
import '../../services/subscription_service.dart';
import '../../l10n/l10n.dart';
import '../journal/entry_widgets.dart';
import '../paywall/pro_widgets.dart';
import '../routines/routine_widgets.dart';
import 'priority_sheet.dart';

/// Sunday flow: look back → entries → write → plan next week.
/// With [planOnly], it's just the planning step for [weekStart].
class WeeklyReviewScreen extends ConsumerStatefulWidget {
  const WeeklyReviewScreen({super.key, required this.weekStart, this.planOnly = false});
  final String weekStart;
  final bool planOnly;

  @override
  ConsumerState<WeeklyReviewScreen> createState() => _WeeklyReviewScreenState();
}

class _WeeklyReviewScreenState extends ConsumerState<WeeklyReviewScreen> {
  static const _stepCount = 4;
  int _step = 0;

  static String _stepName(AppLocalizations l, int step) => switch (step) {
        0 => l.reviewStepLookBack,
        1 => l.reviewStepEntries,
        2 => l.reviewStepWrite,
        _ => l.reviewStepPlan,
      };

  String get _nextWeek => Dates.addDaysKey(widget.weekStart, 7);

  @override
  void initState() {
    super.initState();
    Analytics.track(widget.planOnly ? 'week_plan_started' : 'weekly_review_started');
    // A snackbar from the previous screen would cover this flow's bottom button.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
    });
  }

  Future<void> _next() async {
    if (_step < _stepCount - 1) {
      setState(() => _step++);
      return;
    }
    await ref.read(weekRepoProvider).saveReview(widget.weekStart, complete: true);
    Analytics.track('weekly_review_completed');
    unawaited(ref.read(reviewServiceProvider).recordMeaningfulAction());
    if (!mounted) return;
    showSnack(context, context.l10n.reviewDoneSnack);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (widget.planOnly) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
          title: Text(l.reviewPlanTitle(Dates.weekLabel(widget.weekStart))),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(child: _PlanStep(weekStart: widget.weekStart, previousWeek: Dates.addDaysKey(widget.weekStart, -7))),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: PrimaryButton(
                  label: l.reviewDone,
                  onPressed: () {
                    Analytics.track('week_planned');
                    context.pop();
                  },
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
        title: Text(l.reviewWeekOfTitle(Dates.weekLabel(widget.weekStart))),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Row(
                children: [
                  for (var i = 0; i < _stepCount; i++)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _step = i),
                        child: Container(
                          height: 4,
                          margin: EdgeInsets.only(right: i == _stepCount - 1 ? 0 : 6),
                          decoration: BoxDecoration(
                            color: i <= _step ? AppColors.kiwi400 : AppColors.borderSubtle,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: switch (_step) {
                0 => _LookBackStep(weekStart: widget.weekStart),
                1 => _EntriesStep(weekStart: widget.weekStart),
                2 => _WriteStep(weekStart: widget.weekStart),
                _ => _PlanStep(weekStart: _nextWeek, previousWeek: widget.weekStart),
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: PrimaryButton(
                label: _step == _stepCount - 1 ? l.reviewFinish : l.reviewNextStep(_stepName(l, _step + 1)),
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Step 1 ---

class _LookBackStep extends ConsumerWidget {
  const _LookBackStep({required this.weekStart});
  final String weekStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(weekTasksProvider(weekStart)).valueOrNull ?? [];
    final priorities = ref.watch(prioritiesProvider(weekStart)).valueOrNull ?? [];
    final reflected = ref.watch(reflectedDaysProvider(weekStart)).valueOrNull ?? {};
    final isPro = ref.watch(isProProvider);

    final active = tasks.where((t) => t.status != TaskStatus.dropped).toList();
    final focus = active.where((t) => t.isFocus).toList();
    final focusDone = focus.where((t) => t.status == TaskStatus.done).length;
    final allDone = active.where((t) => t.status == TaskStatus.done).length;
    final carried = tasks.where((t) => t.carryCount >= 2).toList()
      ..sort((a, b) => b.carryCount.compareTo(a.carryCount));
    final dropped = tasks.where((t) => t.status == TaskStatus.dropped).toList();
    final l = context.l10n;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      children: [
        Text(l.reviewLookBackTitle, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        Row(
          children: [
            _Stat(value: '$focusDone/${focus.length}', label: l.reviewStatFocusDone),
            const SizedBox(width: 10),
            _Stat(value: '$allDone/${active.length}', label: l.reviewStatAllTasks),
            const SizedBox(width: 10),
            _Stat(value: '${reflected.length}/7', label: l.reviewStatDaysReflected),
          ],
        ),
        _MoodAndDecisions(weekStart: weekStart),
        const SizedBox(height: 24),
        SectionLabel(l.weekPrioritiesLabel),
        if (priorities.isEmpty)
          Text(l.reviewNoPriorities,
              style: const TextStyle(color: AppColors.contentSecondary)),
        for (final p in priorities) _PriorityReviewRow(item: p, tasks: tasks),
        RoutinesReview(weekStart: weekStart),
        if (isPro && carried.isNotEmpty) ...[
          const SizedBox(height: 24),
          SectionLabel(l.reviewKeptPushed),
          Text(l.reviewKeptPushedHint,
              style: const TextStyle(color: AppColors.contentSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          for (final t in carried.take(5))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(child: Text(t.title)),
                  TagChip('${t.carryCount}×', background: AppColors.mistakeBg, color: AppColors.mistake),
                ],
              ),
            ),
        ] else if (!isPro && carried.isNotEmpty) ...[
          const SizedBox(height: 24),
          KinwiiCard(
            color: AppColors.surfaceAlt,
            onTap: () => showPaywall(ref, ProPlacement.weeklyInsights),
            child: Text(
              l.reviewKeptPushedPro(carried.length),
              style: const TextStyle(color: AppColors.contentSecondary),
            ),
          ),
        ],
        if (dropped.isNotEmpty) ...[
          const SizedBox(height: 24),
          SectionLabel(l.reviewDropped),
          for (final t in dropped)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Text(
                t.dropReason == null ? t.title : '${t.title} — ${t.dropReason}',
                style: const TextStyle(color: AppColors.contentSecondary),
              ),
            ),
        ],
      ],
    );
  }
}

/// The week's mood (a bar per day), how steady it was, and how many
/// decisions were thought through for the long term.
class _MoodAndDecisions extends ConsumerWidget {
  const _MoodAndDecisions({required this.weekStart});
  final String weekStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(weekDaysProvider(weekStart)).valueOrNull ?? [];
    final entries = ref.watch(weekEntriesProvider(weekStart)).valueOrNull ?? [];
    final byDate = {for (final d in days) d.date: d};
    final moods = days.where((d) => d.mood != null).toList();
    final steadyDays = days.where((d) => d.steady != null).toList();
    final decisions = entries.where((e) => e.kind == EntryKind.decision).toList();
    if (moods.isEmpty && steadyDays.isEmpty && decisions.isEmpty) return const SizedBox.shrink();

    final avg = moods.isEmpty ? null : moods.map((d) => d.mood!).reduce((a, b) => a + b) / moods.length;
    final steady = steadyDays.where((d) => d.steady == Steadiness.yes).length;
    final lowest = moods.isEmpty ? null : (moods.toList()..sort((a, b) => a.mood!.compareTo(b.mood!))).first;
    final longTerm = decisions.where((e) => e.longTerm == true).length;
    final rushed = decisions.where((e) => e.longTerm == false).length;
    final l = context.l10n;
    // The locale's narrow weekday names (index 0 = Sunday); the week starts on Monday.
    final narrowDays = DateFormat.E().dateSymbols.STANDALONENARROWWEEKDAYS;

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(l.reviewMoodAndDecisions),
          KinwiiCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (moods.isNotEmpty) ...[
                  SizedBox(
                    height: 64,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < 7; i++)
                          Expanded(
                            child: Builder(builder: (context) {
                              final mood = byDate[Dates.addDaysKey(weekStart, i)]?.mood;
                              return Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Container(
                                    width: 18,
                                    height: mood == null ? 3 : mood * 8.0,
                                    decoration: BoxDecoration(
                                      color: mood == null
                                          ? AppColors.borderSubtle
                                          : mood <= 2
                                              ? AppColors.mistake
                                              : AppColors.kiwi400,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(narrowDays[(i + 1) % 7],
                                      style: const TextStyle(fontSize: 11, color: AppColors.contentTertiary)),
                                ],
                              );
                            }),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  [
                    if (avg != null) l.reviewMoodAverage(NumberFormat('0.0').format(avg)),
                    if (steadyDays.isNotEmpty) l.reviewSteadyDays(steady, steadyDays.length),
                  ].join(' · '),
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                if (lowest != null && lowest.mood! <= 3 && lowest.moodNote != null) ...[
                  const SizedBox(height: 4),
                  Text(l.reviewLowestMood(Dates.dayLabel(lowest.date), lowest.moodNote!),
                      style: const TextStyle(fontSize: 13, color: AppColors.contentSecondary)),
                ],
                if (decisions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    [
                      l.reviewDecisionCount(decisions.length),
                      if (longTerm > 0) l.reviewDecisionsLongTerm(longTerm),
                      if (rushed > 0) l.reviewDecisionsRushed(rushed),
                    ].join(' · '),
                    style: TextStyle(
                        fontSize: 13, color: rushed > longTerm ? AppColors.mistake : AppColors.contentSecondary),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: KinwiiCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppColors.contentSecondary)),
          ],
        ),
      ),
    );
  }
}

class _PriorityReviewRow extends ConsumerWidget {
  const _PriorityReviewRow({required this.item, required this.tasks});
  final PriorityWithGoal item;
  final List<TaskItem> tasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = item.priority;
    final linked = tasks.where((t) => t.priorityId == p.id && t.status != TaskStatus.dropped);
    final done = linked.where((t) => t.status == TaskStatus.done).length;
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: KinwiiCard(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.title, style: const TextStyle(fontWeight: FontWeight.w500)),
                  Text(
                    [
                      if (linked.isNotEmpty) l.weekPriorityTasks(done, linked.length),
                      if (p.doneDefinition != null) l.weekPriorityDoneDefinition(p.doneDefinition!),
                    ].join(' · '),
                    style: const TextStyle(fontSize: 12, color: AppColors.contentTertiary),
                  ),
                ],
              ),
            ),
            SegmentedButton<PriorityStatus>(
              showSelectedIcon: false,
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
              segments: [
                ButtonSegment(value: PriorityStatus.done, label: Text(l.reviewSegmentDone)),
                ButtonSegment(value: PriorityStatus.open, label: Text(l.reviewSegmentNotYet)),
              ],
              selected: {p.status == PriorityStatus.done ? PriorityStatus.done : PriorityStatus.open},
              onSelectionChanged: (s) =>
                  ref.read(weekRepoProvider).setPriorityStatus(p.id, s.first),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Step 2 ---

class _EntriesStep extends ConsumerStatefulWidget {
  const _EntriesStep({required this.weekStart});
  final String weekStart;

  @override
  ConsumerState<_EntriesStep> createState() => _EntriesStepState();
}

class _EntriesStepState extends ConsumerState<_EntriesStep> {
  WeeklyInsight? _insight;
  bool _loading = false;
  bool _tried = false;

  Future<void> _summarize(List<Entry> entries) async {
    setState(() => _loading = true);
    final tasks = await ref.read(taskRepoProvider).week(widget.weekStart);
    final focus = tasks.where((t) => t.isFocus && t.status != TaskStatus.dropped).toList();
    final priorities = await ref.read(weekRepoProvider).priorities(widget.weekStart);
    final carried = await ref.read(taskRepoProvider).mostCarried(widget.weekStart);
    final insight = await ref.read(aiServiceProvider).weeklySummary(
          entries: entries,
          focusDone: focus.where((t) => t.status == TaskStatus.done).length,
          focusPlanned: focus.length,
          priorities: priorities.map((p) => p.title).toList(),
          mostCarried: carried.map((t) => t.title).toList(),
        );
    Analytics.track('ai_used', {'job': 'weekly_summary', 'ai': insight != null});
    if (insight != null) {
      await ref.read(weekRepoProvider).saveReview(widget.weekStart,
          aiSummary: [insight.summary, ...insight.repeats.map((r) => '↻ $r')].join('\n'));
    }
    if (mounted) {
      setState(() {
        _insight = insight;
        _loading = false;
        _tried = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = ref.watch(weekEntriesProvider(widget.weekStart)).valueOrNull ?? [];
    final week = ref.watch(weekProvider(widget.weekStart)).valueOrNull;
    final aiAvailable = ref.watch(aiAvailableProvider).valueOrNull ?? false;
    final isPro = ref.watch(isProProvider);
    final saved = week?.aiSummary;
    final l = context.l10n;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      children: [
        Text(l.reviewEntriesTitle, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        if (aiAvailable && isPro && entries.isNotEmpty) ...[
          if (_insight != null || saved != null)
            KinwiiCard(
              color: AppColors.kiwi50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.auto_awesome, size: 16, color: AppColors.kiwi600),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(l.reviewSummaryHeader,
                          style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.kiwi700)),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  Text(_insight?.summary ?? saved!.split('\n').first, style: const TextStyle(height: 1.5)),
                  for (final r in _insight?.repeats ??
                      saved!.split('\n').skip(1).map((l) => l.replaceFirst('↻ ', '')))
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.repeat, size: 16, color: AppColors.mistake),
                          const SizedBox(width: 6),
                          Expanded(child: Text(r, style: const TextStyle(color: AppColors.mistake))),
                        ],
                      ),
                    ),
                ],
              ),
            )
          else
            OutlinedButton.icon(
              onPressed: _loading ? null : () => _summarize(entries),
              icon: _loading
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.auto_awesome_outlined, size: 18),
              label: Text(_tried ? l.reviewSummarizeRetry : l.reviewSummarize),
            ),
          const SizedBox(height: 20),
        ],
        if (entries.isEmpty)
          Text(
            l.reviewNoEntries,
            style: const TextStyle(color: AppColors.contentSecondary, height: 1.5),
          ),
        for (final kind in [EntryKind.learning, EntryKind.mistake, EntryKind.improvement, EntryKind.decision, EntryKind.note])
          if (entries.any((e) => e.kind == kind)) ...[
            SectionLabel(l.reviewSectionCount(kind.pluralLabel, entries.where((e) => e.kind == kind).length)),
            for (final e in entries.where((e) => e.kind == kind))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: EntryCard(entry: e, showDate: true),
              ),
            const SizedBox(height: 16),
          ],
      ],
    );
  }
}

// --- Step 3 ---

class _WriteStep extends ConsumerWidget {
  const _WriteStep({required this.weekStart});
  final String weekStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = ref.watch(weekProvider(weekStart));
    // Captured now: WritingField also saves in dispose(), when ref can't be used.
    final weekRepo = ref.read(weekRepoProvider);
    final l = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      children: [
        Text(l.reviewWriteTitle, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          l.reviewWritePrompt,
          style: const TextStyle(color: AppColors.contentSecondary, height: 1.5),
        ),
        const SizedBox(height: 16),
        if (week.hasValue)
          WritingField(
            key: ValueKey('review-$weekStart'),
            initialText: week.value?.reviewText ?? '',
            minLines: 10,
            large: true,
            hint: l.reviewWriteHint,
            onSave: (t) => weekRepo.saveReview(weekStart, reviewText: t),
          ),
      ],
    );
  }
}

// --- Step 4 (also the standalone planner) ---

class _PlanStep extends ConsumerWidget {
  const _PlanStep({required this.weekStart, required this.previousWeek});
  final String weekStart;
  final String previousWeek;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = ref.watch(weekProvider(weekStart));
    // Captured now: WritingField also saves in dispose(), when ref can't be used.
    final weekRepo = ref.read(weekRepoProvider);
    final priorities = ref.watch(prioritiesProvider(weekStart)).valueOrNull ?? [];
    final goals = ref.watch(activeGoalsProvider).valueOrNull ?? [];
    final lastWeekEntries = ref.watch(weekEntriesProvider(previousWeek)).valueOrNull ?? [];
    final openImprovements =
        lastWeekEntries.where((e) => e.kind == EntryKind.improvement && e.taskId == null).toList();
    final lastPriorities = ref.watch(prioritiesProvider(previousWeek)).valueOrNull ?? [];
    final unfinished = lastPriorities
        .where((p) =>
            p.priority.status == PriorityStatus.open &&
            !priorities.any((n) => n.priority.title == p.priority.title))
        .toList();
    final l = context.l10n;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      children: [
        Text(l.reviewPlanTitle(Dates.weekLabel(weekStart)), style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        SectionLabel(l.weekIntentionLabel),
        if (week.hasValue)
          WritingField(
            key: ValueKey('plan-intention-$weekStart'),
            initialText: week.value?.intention ?? '',
            minLines: 1,
            hint: l.reviewPlanIntentionHint,
            onSave: (t) => weekRepo.setIntention(weekStart, t),
          ),
        const SizedBox(height: 20),
        SectionLabel(l.reviewPlanPrioritiesHeader(priorities.length, WeekRepository.maxPriorities)),
        Text(l.reviewPlanPrioritiesHint,
            style: const TextStyle(color: AppColors.contentSecondary, fontSize: 13)),
        const SizedBox(height: 10),
        for (final p in priorities)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: KinwiiCard(
              onTap: () => showPrioritySheet(context, weekStart: weekStart, priority: p.priority),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.flag_outlined, size: 18, color: AppColors.kiwi500),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.priority.title, style: const TextStyle(fontWeight: FontWeight.w500)),
                        if (p.goal != null)
                          Text(p.goal!.title,
                              style: const TextStyle(fontSize: 12, color: AppColors.contentTertiary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (priorities.length < WeekRepository.maxPriorities) ...[
          for (final g in goals)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => showPrioritySheet(context, weekStart: weekStart, goalId: g.id),
                icon: const Icon(Icons.add, size: 18),
                label: Text(l.reviewPriorityForGoal(g.title), overflow: TextOverflow.ellipsis),
              ),
            ),
          if (goals.isEmpty)
            TextButton.icon(
              onPressed: () => showPrioritySheet(context, weekStart: weekStart),
              icon: const Icon(Icons.add, size: 18),
              label: Text(l.reviewAddPriority),
            ),
        ],
        if (unfinished.isNotEmpty) ...[
          const SizedBox(height: 20),
          SectionLabel(l.reviewUnfinished),
          for (final p in unfinished)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Expanded(child: Text(p.priority.title)),
                  TextButton(
                    onPressed: priorities.length >= WeekRepository.maxPriorities
                        ? null
                        : () => ref.read(weekRepoProvider).addPriority(weekStart,
                            title: p.priority.title,
                            goalId: p.priority.goalId,
                            doneDefinition: p.priority.doneDefinition),
                    child: Text(l.reviewCarryOver),
                  ),
                ],
              ),
            ),
        ],
        if (openImprovements.isNotEmpty) ...[
          const SizedBox(height: 20),
          SectionLabel(l.reviewImprovementsNoted),
          Text(l.reviewImprovementsHint,
              style: const TextStyle(color: AppColors.contentSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          for (final e in openImprovements.take(6))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: EntryCard(
                entry: e,
                showDate: true,
                trailing: TextButton(
                  onPressed: () async {
                    final result = await ref.read(aiServiceProvider).improvementToTask(e.body);
                    if (!context.mounted) return;
                    final title = await promptText(context,
                        title: l.reviewTaskForDay(Dates.dayLabel(weekStart)),
                        initial: result.value,
                        action: l.weekAddTask);
                    if (title == null || title.isEmpty) return;
                    if (!context.mounted || !await ensureCanPlan(context, ref, weekStart)) return;
                    final id = await ref.read(taskRepoProvider).add(title: title, date: weekStart);
                    await ref.read(journalRepoProvider).linkTask(e.id, id);
                    Analytics.track('improvement_to_task');
                  },
                  child: Text(l.weekAddTask),
                ),
              ),
            ),
        ],
      ],
    );
  }
}
