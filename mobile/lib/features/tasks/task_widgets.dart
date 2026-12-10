import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/widgets/common.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/task_repository.dart';
import '../../data/repositories/week_repository.dart';
import '../../services/analytics_service.dart';
import '../paywall/pro_widgets.dart';

/// One task row: checkbox, title, priority tag, carry badge, actions menu.
class TaskTile extends ConsumerWidget {
  const TaskTile({
    super.key,
    required this.task,
    this.priority,
    this.showDate = false,
  });

  final TaskItem task;
  final PriorityWithGoal? priority;
  final bool showDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(taskRepoProvider);
    final done = task.status == TaskStatus.done;
    final dropped = task.status == TaskStatus.dropped;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => showTaskSheet(context, ref, task: task),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Check(
              done: done,
              dropped: dropped,
              focus: task.isFocus,
              onTap: () {
                if (dropped) {
                  repo.setDone(task, false);
                  return;
                }
                repo.setDone(task, !done);
                if (!done) {
                  Analytics.track('task_completed', {'focus': task.isFocus});
                }
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        fontWeight: task.isFocus ? FontWeight.w500 : FontWeight.w400,
                        color: done || dropped
                            ? AppColors.contentTertiary
                            : AppColors.content,
                        decoration: done || dropped ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (priority != null ||
                        task.carryCount > 0 ||
                        showDate ||
                        (dropped && task.dropReason != null) ||
                        task.notes != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (showDate && task.date != null)
                              TagChip(Dates.dayLabel(task.date!),
                                  background: AppColors.surfaceAlt,
                                  color: AppColors.contentSecondary),
                            if (priority != null)
                              TagChip(priority!.priority.title),
                            if (task.carryCount > 0)
                              TagChip(
                                'carried ${task.carryCount}×',
                                background: task.carryCount >= 2
                                    ? AppColors.mistakeBg
                                    : AppColors.surfaceAlt,
                                color: task.carryCount >= 2
                                    ? AppColors.mistake
                                    : AppColors.contentSecondary,
                              ),
                            if (task.notes != null)
                              const Icon(Icons.notes, size: 14, color: AppColors.contentTertiary),
                            if (dropped && task.dropReason != null)
                              Text('Dropped: ${task.dropReason}',
                                  style: const TextStyle(
                                      fontSize: 12, color: AppColors.contentTertiary)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            _TaskMenu(task: task),
          ],
        ),
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({required this.done, required this.dropped, required this.focus, required this.onTap});
  final bool done;
  final bool dropped;
  final bool focus;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: done ? AppColors.kiwi400 : Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: done
                  ? AppColors.kiwi400
                  : focus
                      ? AppColors.kiwi500
                      : AppColors.contentTertiary,
              width: focus ? 2 : 1.5,
            ),
          ),
          child: done
              ? const Icon(Icons.check, size: 16, color: Colors.white)
              : dropped
                  ? const Icon(Icons.close, size: 14, color: AppColors.contentTertiary)
                  : null,
        ),
      ),
    );
  }
}

enum _TaskAction { tomorrow, pickDay, later, drop, delete }

class _TaskMenu extends ConsumerWidget {
  const _TaskMenu({required this.task});
  final TaskItem task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(taskRepoProvider);
    final open = task.status == TaskStatus.open;
    return PopupMenuButton<_TaskAction>(
      icon: const Icon(Icons.more_horiz, size: 20, color: AppColors.contentTertiary),
      padding: EdgeInsets.zero,
      onSelected: (action) async {
        switch (action) {
          case _TaskAction.tomorrow:
            final base = task.date ?? Dates.todayKey();
            final target = base.compareTo(Dates.todayKey()) < 0
                ? Dates.addDaysKey(Dates.todayKey(), 1)
                : Dates.addDaysKey(base, 1);
            await repo.moveTo(task, target);
            Analytics.track('task_carried');
          case _TaskAction.pickDay:
            final picked = await showDatePicker(
              context: context,
              initialDate: Dates.today(),
              firstDate: Dates.addDays(Dates.today(), -60),
              lastDate: Dates.addDays(Dates.today(), 365),
            );
            if (picked != null) await repo.moveTo(task, Dates.key(picked));
          case _TaskAction.later:
            await repo.moveTo(task, null);
          case _TaskAction.drop:
            if (!context.mounted) return;
            final reason = await promptText(context,
                title: 'Drop this task?',
                hint: 'Why? (optional, helps your weekly review)',
                action: 'Drop');
            if (reason != null) await repo.drop(task, reason: reason);
          case _TaskAction.delete:
            await repo.delete(task.id);
        }
      },
      itemBuilder: (context) => [
        if (open || task.status == TaskStatus.dropped) ...[
          const PopupMenuItem(value: _TaskAction.tomorrow, child: Text('Move to tomorrow')),
          const PopupMenuItem(value: _TaskAction.pickDay, child: Text('Move to a day…')),
          const PopupMenuItem(value: _TaskAction.later, child: Text('Later (no date)')),
        ],
        if (open) const PopupMenuItem(value: _TaskAction.drop, child: Text('Drop…')),
        const PopupMenuItem(
          value: _TaskAction.delete,
          child: Text('Delete', style: TextStyle(color: AppColors.danger)),
        ),
      ],
    );
  }
}

/// Add (task == null) or edit a task.
Future<void> showTaskSheet(
  BuildContext context,
  WidgetRef ref, {
  TaskItem? task,
  String? date,
  bool focus = false,
  int? priorityId,
}) {
  return showKinwiiSheet(
    context,
    _TaskSheet(task: task, date: task?.date ?? date, focus: task?.isFocus ?? focus, priorityId: task?.priorityId ?? priorityId),
  );
}

class _TaskSheet extends ConsumerStatefulWidget {
  const _TaskSheet({this.task, this.date, required this.focus, this.priorityId});
  final TaskItem? task;
  final String? date;
  final bool focus;
  final int? priorityId;

  @override
  ConsumerState<_TaskSheet> createState() => _TaskSheetState();
}

class _TaskSheetState extends ConsumerState<_TaskSheet> {
  late final _title = TextEditingController(text: widget.task?.title ?? '');
  late final _notes = TextEditingController(text: widget.task?.notes ?? '');
  late bool _focus = widget.focus;
  late int? _priorityId = widget.priorityId;
  late String? _date = widget.date;
  bool _showNotes = false;

  /// Read in initState: edits also save in dispose(), when ref can't be used.
  late final TaskRepository _repo;

  /// The task as last saved (editing applies each change as it's made).
  late TaskItem? _task = widget.task;
  bool _deleted = false;

  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(taskRepoProvider);
    _showNotes = (widget.task?.notes ?? '').isNotEmpty;
  }

  @override
  void dispose() {
    // Editing saves the title and notes on the way out (no Save button).
    if (_isEdit && !_deleted) unawaited(_saveFields());
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  /// Editing: writes the title, notes, focus and priority as they stand.
  Future<void> _saveFields() {
    final t = _task!;
    final title = _title.text.trim();
    return _repo.edit(t.id,
        title: title.isEmpty ? t.title : title,
        notes: _notes.text,
        priorityId: _priorityId,
        isFocus: _focus);
  }

  /// Editing: a new day applies at once (and counts as carrying it forward).
  Future<void> _changeDate(String? date) async {
    if (!_isEdit) {
      setState(() => _date = date);
      return;
    }
    if (date == _date) return;
    if (!await ensureCanPlan(context, ref, date)) return;
    final moved = date != null &&
        (await _repo.day(date))
                .where((t) => t.isFocus && t.id != _task!.id && t.status != TaskStatus.dropped)
                .length >=
            TaskRepository.maxFocusPerDay;
    if (!mounted) return;
    setState(() {
      _date = date;
      // That day's focus list is full: keep it, as an other task.
      if (moved && _focus) _focus = false;
    });
    await _saveFields();
    await _repo.moveTo(_task!, date);
    _task = await _repo.byId(_task!.id);
  }

  void _set(VoidCallback change) {
    setState(change);
    if (_isEdit) unawaited(_saveFields());
  }

  Future<void> _save({bool keepOpen = false}) async {
    if (_isEdit) {
      Navigator.pop(context); // dispose() saves the title and notes
      return;
    }
    final title = _title.text.trim();
    if (title.isEmpty) return;
    if (!await ensureCanPlan(context, ref, _date)) return;
    await _repo.add(
        title: title, date: _date, priorityId: _priorityId, isFocus: _focus, notes: _notes.text);
    Analytics.track('task_added', {'focus': _focus});
    if (!mounted) return;
    if (keepOpen) {
      _title.clear();
      _notes.clear();
      setState(() => _focus = false);
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final weekStart = Dates.weekStartKey(_date == null ? Dates.today() : Dates.parse(_date!));
    final priorities = ref.watch(prioritiesProvider(weekStart)).valueOrNull ?? [];
    final dayTasks = _date == null
        ? <TaskItem>[]
        : ref.watch(dayTasksProvider(_date!)).valueOrNull ?? [];
    final focusCount = dayTasks
        .where((t) => t.isFocus && t.id != widget.task?.id && t.status != TaskStatus.dropped)
        .length;
    final focusFull = focusCount >= TaskRepository.maxFocusPerDay && !_focus;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_isEdit ? 'Edit task' : 'New task',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        TextField(
          controller: _title,
          autofocus: !_isEdit,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(hintText: 'What needs doing?'),
          onSubmitted: (_) => _save(keepOpen: !_isEdit),
        ),
        const SizedBox(height: 12),
        if (_showNotes)
          TextField(
            controller: _notes,
            minLines: 2,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Notes'),
          )
        else
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _showNotes = true),
              icon: const Icon(Icons.notes, size: 18),
              label: const Text('Add notes'),
            ),
          ),
        const SizedBox(height: 8),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          value: _focus,
          onChanged: focusFull ? null : (v) => _set(() => _focus = v),
          title: const Text('Focus task'),
          subtitle: Text(focusFull
              ? 'You already have ${TaskRepository.maxFocusPerDay} focus tasks this day'
              : 'One of the ${TaskRepository.maxFocusPerDay} things that matter most'),
        ),
        if (priorities.isNotEmpty) ...[
          const SizedBox(height: 4),
          const SectionLabel('Weekly priority'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('None'),
                selected: _priorityId == null,
                onSelected: (_) => _set(() => _priorityId = null),
              ),
              for (final p in priorities)
                ChoiceChip(
                  label: Text(p.priority.title),
                  selected: _priorityId == p.priority.id,
                  onSelected: (_) => _set(() => _priorityId = p.priority.id),
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        const SectionLabel('When'),
        _DateChoice(date: _date, onChanged: _changeDate),
        const SizedBox(height: 20),
        Row(
          children: [
            if (_isEdit)
              TextButton(
                onPressed: () async {
                  _deleted = true;
                  await _repo.delete(widget.task!.id);
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
              ),
            const Spacer(),
            ElevatedButton(onPressed: _save, child: Text(_isEdit ? 'Done' : 'Add')),
          ],
        ),
      ],
    );
  }
}

class _DateChoice extends StatelessWidget {
  const _DateChoice({required this.date, required this.onChanged});
  final String? date;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final today = Dates.todayKey();
    final tomorrow = Dates.addDaysKey(today, 1);
    final isOther = date != null && date != today && date != tomorrow;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(label: const Text('Today'), selected: date == today, onSelected: (_) => onChanged(today)),
        ChoiceChip(label: const Text('Tomorrow'), selected: date == tomorrow, onSelected: (_) => onChanged(tomorrow)),
        ChoiceChip(
          label: Text(isOther ? Dates.dayLabel(date!) : 'Pick day'),
          selected: isOther,
          onSelected: (_) async {
            final picked = await showDatePicker(
              context: context,
              initialDate: date == null ? Dates.today() : Dates.parse(date!),
              firstDate: Dates.addDays(Dates.today(), -60),
              lastDate: Dates.addDays(Dates.today(), 365),
            );
            if (picked != null) onChanged(Dates.key(picked));
          },
        ),
        ChoiceChip(label: const Text('Later'), selected: date == null, onSelected: (_) => onChanged(null)),
      ],
    );
  }
}

/// Map priority id → priority for quick lookup in task lists.
Map<int, PriorityWithGoal> priorityMap(List<PriorityWithGoal> list) =>
    {for (final p in list) p.priority.id: p};

/// Lookup that also handles tasks whose priority is from another week.
PriorityWithGoal? priorityFor(TaskItem t, Map<int, PriorityWithGoal> map) =>
    t.priorityId == null ? null : map[t.priorityId];
