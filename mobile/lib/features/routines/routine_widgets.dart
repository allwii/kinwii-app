import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/kinwii_card.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/routine_repository.dart';
import '../../l10n/l10n.dart';
import '../../services/analytics_service.dart';
import '../paywall/pro_widgets.dart';

/// Today's routines: the things you do again and again. They sit apart from
/// the 3 focus tasks and never carry over.
class RoutinesCard extends ConsumerWidget {
  const RoutinesCard({super.key, required this.today});
  final String today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routines = ref.watch(activeRoutinesProvider).valueOrNull ?? [];
    final done = ref.watch(routinesDoneProvider(today)).valueOrNull ?? {};
    final weekStart = Dates.weekStartKey(Dates.parse(today));
    final checks = ref.watch(weekRoutineChecksProvider(weekStart)).valueOrNull ?? {};
    final goals = {for (final g in ref.watch(activeGoalsProvider).valueOrNull ?? <Goal>[]) g.id: g};

    final due = routines.where((r) => Weekdays.includes(r.weekdays, today)).toList();
    final doneCount = due.where((r) => done.contains(r.id)).length;
    final l = context.l10n;

    return KinwiiCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4, right: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(l.routinesTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                ),
                if (due.isNotEmpty)
                  Text(l.routinesDoneCount(doneCount, due.length),
                      style: const TextStyle(fontSize: 12, color: AppColors.contentTertiary)),
              ],
            ),
          ),
          if (routines.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l.routinesEmpty,
                style: const TextStyle(color: AppColors.contentSecondary),
              ),
            )
          else if (due.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(l.routinesNoneToday, style: const TextStyle(color: AppColors.contentSecondary)),
            ),
          for (final r in due)
            RoutineTile(
              routine: r,
              date: today,
              done: done.contains(r.id),
              goal: goals[r.goalId],
              weekDone: checks[r.id] ?? const {},
              weekStart: weekStart,
            ),
          TextButton.icon(
            onPressed: () async {
              if (!await ensureCanAddRoutine(context, ref)) return;
              if (context.mounted) await showRoutineSheet(context);
            },
            icon: const Icon(Icons.add, size: 18),
            label: Text(l.routinesAddRoutine),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.kiwi600,
              padding: const EdgeInsets.symmetric(horizontal: 4),
            ),
          ),
        ],
      ),
    );
  }
}

/// One routine: round check, title, goal, and this week's days.
class RoutineTile extends ConsumerWidget {
  const RoutineTile({
    super.key,
    required this.routine,
    required this.date,
    required this.done,
    required this.weekDone,
    required this.weekStart,
    this.goal,
  });

  final Routine routine;
  final String date;
  final bool done;
  final Set<String> weekDone;
  final String weekStart;
  final Goal? goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => showRoutineSheet(context, routine: routine),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              checked: done,
              label: routine.title,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  ref.read(routineRepoProvider).setDone(routine.id, date, !done);
                  if (!done) Analytics.track('routine_done');
                },
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? AppColors.kiwi400 : Colors.white,
                      border: Border.all(
                          color: done ? AppColors.kiwi400 : AppColors.contentTertiary, width: 1.5),
                    ),
                    child: done ? const Icon(Icons.check, size: 15, color: Colors.white) : null,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      routine.title,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        color: done ? AppColors.contentTertiary : AppColors.content,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        WeekDots(routine: routine, weekStart: weekStart, done: weekDone, today: date),
                        if (routine.weekdays != Weekdays.everyDay)
                          Text(Weekdays.label(routine.weekdays),
                              style: const TextStyle(fontSize: 12, color: AppColors.contentTertiary)),
                        if (goal != null) TagChip(goal!.title),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

/// Seven dots, Monday to Sunday: filled when done, ringed when it was due
/// and missed, faint when it isn't scheduled or hasn't come yet.
class WeekDots extends StatelessWidget {
  const WeekDots({
    super.key,
    required this.routine,
    required this.weekStart,
    required this.done,
    required this.today,
  });

  final Routine routine;
  final String weekStart;
  final Set<String> done;
  final String today;

  @override
  Widget build(BuildContext context) {
    final days = Dates.daysOfWeek(weekStart);
    final tally = RoutineRepository.tally(routine, days, done, today);
    return Semantics(
      label: context.l10n.routinesWeekSemantics(tally.done, tally.due),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final d in days)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done.contains(d)
                    ? AppColors.kiwi400
                    : _missed(d)
                        ? Colors.white
                        : AppColors.borderSubtle,
                border: _missed(d) && !done.contains(d)
                    ? Border.all(color: AppColors.contentTertiary, width: 1.2)
                    : null,
              ),
            ),
        ],
      ),
    );
  }

  /// Due on [d], and [d] is over (or today).
  bool _missed(String d) =>
      Weekdays.includes(routine.weekdays, d) &&
      d.compareTo(routine.startDate) >= 0 &&
      d.compareTo(today) < 0;
}

/// Add (routine == null) or edit a routine.
Future<void> showRoutineSheet(BuildContext context, {Routine? routine}) =>
    showKinwiiSheet(context, _RoutineSheet(routine: routine));

class _RoutineSheet extends ConsumerStatefulWidget {
  const _RoutineSheet({this.routine});
  final Routine? routine;

  @override
  ConsumerState<_RoutineSheet> createState() => _RoutineSheetState();
}

enum _Schedule { everyDay, weekdays, custom }

class _RoutineSheetState extends ConsumerState<_RoutineSheet> {
  late final _title = TextEditingController(text: widget.routine?.title ?? '');
  late int? _goalId = widget.routine?.goalId;
  late int _mask = widget.routine?.weekdays ?? Weekdays.everyDay;
  late _Schedule _schedule = _mask == Weekdays.everyDay
      ? _Schedule.everyDay
      : _mask == Weekdays.workdays
          ? _Schedule.weekdays
          : _Schedule.custom;

  bool get _isEdit => widget.routine != null;
  bool _deleted = false;

  /// Read in initState: edits also save in dispose(), when ref can't be used.
  late final RoutineRepository _repo;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(routineRepoProvider);
  }

  @override
  void dispose() {
    // Editing saves as it goes; the title is saved on the way out.
    if (_isEdit && !_deleted) _saveEdit();
    _title.dispose();
    super.dispose();
  }

  void _saveEdit() {
    final title = _title.text.trim();
    _repo.edit(widget.routine!.id,
        title: title.isEmpty ? widget.routine!.title : title,
        goalId: _goalId,
        // No days picked: keep the last schedule rather than none.
        weekdays: _mask == 0 ? widget.routine!.weekdays : _mask);
  }

  /// A change to the schedule or goal: applies at once when editing.
  void _set(VoidCallback change) {
    setState(change);
    if (_isEdit && _mask != 0) _saveEdit();
  }

  Future<void> _save() async {
    if (_isEdit) {
      Navigator.pop(context); // dispose() saves the title
      return;
    }
    final title = _title.text.trim();
    if (title.isEmpty || _mask == 0) return;
    await _repo.add(title: title, goalId: _goalId, weekdays: _mask);
    Analytics.track('routine_added', {'schedule': _schedule.name});
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(activeGoalsProvider).valueOrNull ?? [];
    final l = context.l10n;
    // Monday to Sunday in the user's language (1 Jan 2024 was a Monday).
    final weekdays = [for (var i = 0; i < 7; i++) DateTime(2024, 1, 1 + i)];
    final letters = [for (final d in weekdays) DateFormat.EEEEE().format(d)];
    final names = [for (final d in weekdays) DateFormat.EEEE().format(d)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_isEdit ? l.routinesEditTitle : l.routinesNewTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(
          l.routinesSheetIntro,
          style: const TextStyle(color: AppColors.contentSecondary, fontSize: 13),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _title,
          autofocus: !_isEdit,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(hintText: l.routinesTitleHint),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 16),
        SectionLabel(l.routinesHowOften),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: Text(l.routinesEveryDay),
              selected: _schedule == _Schedule.everyDay,
              onSelected: (_) => _set(() {
                _schedule = _Schedule.everyDay;
                _mask = Weekdays.everyDay;
              }),
            ),
            ChoiceChip(
              label: Text(l.routinesWeekdays),
              selected: _schedule == _Schedule.weekdays,
              onSelected: (_) => _set(() {
                _schedule = _Schedule.weekdays;
                _mask = Weekdays.workdays;
              }),
            ),
            ChoiceChip(
              label: Text(l.routinesPickDays),
              selected: _schedule == _Schedule.custom,
              onSelected: (_) => setState(() => _schedule = _Schedule.custom),
            ),
          ],
        ),
        if (_schedule == _Schedule.custom) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 7; i++)
                Semantics(
                  label: names[i],
                  selected: _mask & (1 << i) != 0,
                  button: true,
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: () => _set(() => _mask ^= 1 << i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _mask & (1 << i) != 0 ? AppColors.kiwi400 : AppColors.surfaceAlt,
                      ),
                      child: Text(
                        letters[i],
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: _mask & (1 << i) != 0 ? Colors.white : AppColors.contentSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (_mask == 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l.routinesPickOneDay,
                  style: const TextStyle(fontSize: 13, color: AppColors.mistake)),
            ),
        ],
        if (goals.isNotEmpty) ...[
          const SizedBox(height: 16),
          SectionLabel(l.routinesGoal),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(l.routinesNone),
                selected: _goalId == null,
                onSelected: (_) => _set(() => _goalId = null),
              ),
              for (final g in goals)
                ChoiceChip(
                  label: Text(g.title),
                  selected: _goalId == g.id,
                  onSelected: (_) => _set(() => _goalId = g.id),
                ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            if (_isEdit)
              TextButton(
                onPressed: () async {
                  final ok = await confirm(context,
                      title: l.routinesDeleteTitle,
                      message: l.routinesDeleteMessage);
                  if (!ok) return;
                  _deleted = true;
                  await _repo.delete(widget.routine!.id);
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text(l.routinesDelete, style: const TextStyle(color: AppColors.danger)),
              ),
            const Spacer(),
            ElevatedButton(onPressed: _save, child: Text(_isEdit ? l.routinesDone : l.routinesAdd)),
          ],
        ),
      ],
    );
  }
}

/// The weekly review's look at routines: days done out of days due.
class RoutinesReview extends ConsumerWidget {
  const RoutinesReview({super.key, required this.weekStart});
  final String weekStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weekEnd = Dates.addDaysKey(weekStart, 6);
    final today = ref.watch(todayKeyProvider);
    final routines = (ref.watch(allRoutinesProvider).valueOrNull ?? [])
        .where((r) => r.startDate.compareTo(weekEnd) <= 0)
        .toList();
    if (routines.isEmpty) return const SizedBox.shrink();
    final checks = ref.watch(weekRoutineChecksProvider(weekStart)).valueOrNull ?? {};
    final days = Dates.daysOfWeek(weekStart);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        SectionLabel(context.l10n.routinesTitle),
        for (final r in routines)
          Builder(builder: (context) {
            final done = checks[r.id] ?? const <String>{};
            final t = RoutineRepository.tally(r, days, done, today);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: KinwiiCard(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.title, style: const TextStyle(fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          WeekDots(routine: r, weekStart: weekStart, done: done, today: today),
                        ],
                      ),
                    ),
                    Text(
                      context.l10n.routinesReviewTally(t.done, t.due),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: t.due > 0 && t.done < t.due ? AppColors.mistake : AppColors.kiwi600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
