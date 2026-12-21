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
import '../../l10n/l10n.dart';
import '../tasks/task_widgets.dart';
import 'priority_sheet.dart';

final _selectedWeekProvider =
    StateProvider<String>((ref) => Dates.weekStartKey(Dates.parse(ref.watch(todayKeyProvider))));
final _selectedDayProvider = StateProvider<String>((ref) => ref.watch(todayKeyProvider));

class WeekScreen extends ConsumerWidget {
  const WeekScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayKeyProvider);
    final weekStart = ref.watch(_selectedWeekProvider);
    final thisWeek = Dates.weekStartKey(Dates.parse(today));
    final week = ref.watch(weekProvider(weekStart));
    // Captured now: WritingField also saves in dispose(), when ref can't be used.
    final weekRepo = ref.read(weekRepoProvider);
    final priorities = ref.watch(prioritiesProvider(weekStart)).valueOrNull ?? [];
    final tasks = ref.watch(weekTasksProvider(weekStart)).valueOrNull ?? [];
    final reflected = ref.watch(reflectedDaysProvider(weekStart)).valueOrNull ?? {};
    var selectedDay = ref.watch(_selectedDayProvider);
    if (!Dates.daysOfWeek(weekStart).contains(selectedDay)) {
      selectedDay = weekStart == thisWeek ? today : weekStart;
    }
    final pMap = priorityMap(priorities);
    final reviewed = week.valueOrNull?.reviewedAt != null;
    final isPast = weekStart.compareTo(thisWeek) < 0;
    final isLateInWeek = weekStart == thisWeek && Dates.parse(today).weekday >= DateTime.saturday;
    final l = context.l10n;

    void goWeek(int delta) {
      ref.read(_selectedWeekProvider.notifier).state = Dates.addDaysKey(weekStart, 7 * delta);
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 120),
          children: [
            Row(
              children: [
                IconButton(onPressed: () => goWeek(-1), icon: const Icon(Icons.chevron_left)),
                Expanded(
                  child: GestureDetector(
                    onTap: () => ref.read(_selectedWeekProvider.notifier).state = thisWeek,
                    child: Column(
                      children: [
                        Text(Dates.weekLabel(weekStart),
                            style: Theme.of(context).textTheme.headlineMedium),
                        Text(
                          weekStart == thisWeek
                              ? l.weekThisWeek
                              : weekStart == Dates.addDaysKey(thisWeek, 7)
                                  ? l.weekNextWeek
                                  : isPast
                                      ? l.weekTapToGoToThisWeek
                                      : l.weekUpcoming,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12, color: AppColors.contentTertiary),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(onPressed: () => goWeek(1), icon: const Icon(Icons.chevron_right)),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if ((isLateInWeek || isPast) && !reviewed) ...[
                    const SizedBox(height: 12),
                    KinwiiCard(
                      color: AppColors.kiwi400,
                      onTap: () => context.push('/week/review?week=$weekStart'),
                      child: Row(
                        children: [
                          const Icon(Icons.auto_stories_outlined, color: Colors.white),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(l.weekReviewBanner,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                          ),
                          const Icon(Icons.chevron_right, color: Colors.white),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SectionLabel(l.weekIntentionLabel),
                  if (week.hasValue)
                    WritingField(
                      key: ValueKey('week-intention-$weekStart'),
                      initialText: week.value?.intention ?? '',
                      minLines: 1,
                      hint: l.weekIntentionHint,
                      onSave: (t) => weekRepo.setIntention(weekStart, t),
                    ),
                  const SizedBox(height: 20),
                  SectionLabel(
                    l.weekPrioritiesLabel,
                    trailing: priorities.length < WeekRepository.maxPriorities
                        ? TextButton.icon(
                            onPressed: () => showPrioritySheet(context, weekStart: weekStart),
                            icon: const Icon(Icons.add, size: 16),
                            label: Text(l.weekAdd),
                          )
                        : null,
                  ),
                  if (priorities.isEmpty)
                    KinwiiCard(
                      onTap: () => context.push('/week/plan?week=$weekStart'),
                      child: Text(
                        l.weekNoPriorities,
                        style: const TextStyle(color: AppColors.contentSecondary),
                      ),
                    ),
                  for (final p in priorities)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _PriorityCard(
                        item: p,
                        tasks: tasks.where((t) => t.priorityId == p.priority.id).toList(),
                        weekStart: weekStart,
                      ),
                    ),
                  const SizedBox(height: 20),
                  SectionLabel(l.weekDaysLabel),
                  _DayStrip(
                    weekStart: weekStart,
                    selected: selectedDay,
                    today: today,
                    tasks: tasks,
                    reflected: reflected,
                    onSelect: (d) => ref.read(_selectedDayProvider.notifier).state = d,
                  ),
                  const SizedBox(height: 12),
                  KinwiiCard(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(Dates.longDayLabel(selectedDay),
                                  style: const TextStyle(fontWeight: FontWeight.w600)),
                            ),
                            if (reflected.contains(selectedDay) || selectedDay.compareTo(today) <= 0)
                              TextButton(
                                onPressed: () => context.push(reflected.contains(selectedDay)
                                    ? '/journal/day/$selectedDay'
                                    : '/reflect?date=$selectedDay'),
                                child: Text(reflected.contains(selectedDay) ? l.weekJournalButton : l.weekReflectButton),
                              ),
                          ],
                        ),
                        for (final t in tasks.where((t) => t.date == selectedDay))
                          TaskTile(task: t, priority: priorityFor(t, pMap)),
                        TextButton.icon(
                          onPressed: () => showTaskSheet(context, ref, date: selectedDay),
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(l.weekAddTask),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const _LaterSection(),
                  const SizedBox(height: 20),
                  if (reviewed)
                    KinwiiCard(
                      onTap: () => context.push('/week/review?week=$weekStart'),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: AppColors.kiwi400),
                          const SizedBox(width: 12),
                          Expanded(child: Text(l.weekReviewed)),
                          Text(l.weekOpen, style: const TextStyle(color: AppColors.kiwi600)),
                        ],
                      ),
                    )
                  else if (!isLateInWeek && !isPast)
                    OutlinedButton(
                      onPressed: () => context.push('/week/review?week=$weekStart'),
                      child: Text(l.weekReviewThisWeek),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriorityCard extends ConsumerWidget {
  const _PriorityCard({required this.item, required this.tasks, required this.weekStart});
  final PriorityWithGoal item;
  final List<TaskItem> tasks;
  final String weekStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = item.priority;
    final active = tasks.where((t) => t.status != TaskStatus.dropped).toList();
    final done = active.where((t) => t.status == TaskStatus.done).length;
    final isDone = p.status == PriorityStatus.done;
    final l = context.l10n;

    return KinwiiCard(
      onTap: () => showPrioritySheet(context, weekStart: weekStart, priority: p),
      padding: const EdgeInsets.fromLTRB(8, 10, 12, 10),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              isDone ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isDone ? AppColors.kiwi400 : AppColors.contentTertiary,
            ),
            onPressed: () => ref.read(weekRepoProvider).setPriorityStatus(
                p.id, isDone ? PriorityStatus.open : PriorityStatus.done),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                      color: isDone ? AppColors.contentSecondary : AppColors.content,
                    )),
                Text(
                  [
                    if (item.goal != null) item.goal!.title,
                    if (active.isNotEmpty) l.weekPriorityTasks(done, active.length),
                    if (p.doneDefinition != null) l.weekPriorityDoneDefinition(p.doneDefinition!),
                  ].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.contentTertiary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.weekStart,
    required this.selected,
    required this.today,
    required this.tasks,
    required this.reflected,
    required this.onSelect,
  });
  final String weekStart;
  final String selected;
  final String today;
  final List<TaskItem> tasks;
  final Set<String> reflected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final d in Dates.daysOfWeek(weekStart))
          Expanded(child: _dayCell(d)),
      ],
    );
  }

  Widget _dayCell(String d) {
    final focus = tasks.where((t) => t.date == d && t.isFocus && t.status != TaskStatus.dropped);
    final done = focus.where((t) => t.status == TaskStatus.done).length;
    final isSel = d == selected;
    final date = Dates.parse(d);
    return GestureDetector(
      onTap: () => onSelect(d),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSel ? AppColors.kiwi400 : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: d == today && !isSel ? AppColors.kiwi400 : Colors.transparent, width: 1.5),
        ),
        child: Column(
          children: [
            Text(DateFormat.E().dateSymbols.STANDALONENARROWWEEKDAYS[date.weekday % 7],
                style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w500, color: isSel ? Colors.white : AppColors.contentSecondary)),
            const SizedBox(height: 2),
            Text('${date.day}',
                style: TextStyle(
                    fontWeight: FontWeight.w600, color: isSel ? Colors.white : AppColors.content)),
            const SizedBox(height: 4),
            Text(
              focus.isEmpty ? '·' : '$done/${focus.length}',
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w500, color: isSel ? Colors.white : AppColors.contentTertiary),
            ),
            const SizedBox(height: 2),
            Icon(Icons.edit_note,
                size: 12,
                color: reflected.contains(d)
                    ? (isSel ? Colors.white : AppColors.kiwi500)
                    : Colors.transparent),
          ],
        ),
      ),
    );
  }
}

class _LaterSection extends ConsumerStatefulWidget {
  const _LaterSection();

  @override
  ConsumerState<_LaterSection> createState() => _LaterSectionState();
}

class _LaterSectionState extends ConsumerState<_LaterSection> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final later = ref.watch(laterTasksProvider).valueOrNull ?? [];
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Flexible(
                  child: Text(L10n.upper(l.weekLaterHeader(later.length)),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                          color: AppColors.contentTertiary)),
                ),
                Icon(_open ? Icons.expand_less : Icons.expand_more,
                    size: 18, color: AppColors.contentTertiary),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => showTaskSheet(context, ref),
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(l.weekAdd),
                ),
              ],
            ),
          ),
        ),
        if (_open)
          KinwiiCard(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: later.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(l.weekLaterEmpty,
                        style: const TextStyle(color: AppColors.contentSecondary)),
                  )
                : Column(children: [for (final t in later) TaskTile(task: t)]),
          ),
      ],
    );
  }
}
