import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/kinwii_card.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/goal_repository.dart';
import '../../data/repositories/journal_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/task_repository.dart';
import '../../services/analytics_service.dart';
import '../../l10n/l10n.dart';
import '../journal/entry_widgets.dart';
import '../paywall/pro_widgets.dart';
import '../tasks/task_widgets.dart';

/// The evening reflection: close the day → write → set up tomorrow.
class ReflectionScreen extends ConsumerStatefulWidget {
  const ReflectionScreen({super.key, required this.date});
  final String date;

  @override
  ConsumerState<ReflectionScreen> createState() => _ReflectionScreenState();
}

class _ReflectionScreenState extends ConsumerState<ReflectionScreen> {
  static const _stepCount = 3;
  static const _promptKinds = [
    EntryKind.learning,
    EntryKind.mistake,
    EntryKind.improvement,
    EntryKind.decision,
  ];

  int _step = 0;
  // Captured up front: drafts are also saved in dispose(), where ref is gone.
  late final JournalRepository _journal;
  late final GoalRepository _goals;

  // Prompts mode drafts, one per kind.
  final _drafts = {for (final k in _promptKinds) k: TextEditingController()};

  /// The decision draft's "thought it through" answer.
  bool? _longTerm;

  // Free-write mode.
  final _freeWrite = TextEditingController();
  bool _freeWriteLoaded = false;
  Timer? _freeWriteDebounce;

  String get _tomorrow => Dates.addDaysKey(widget.date, 1);

  @override
  void initState() {
    super.initState();
    _journal = ref.read(journalRepoProvider);
    _goals = ref.read(goalRepoProvider);
    Analytics.track('reflection_started');
    // A snackbar from the previous screen would cover this flow's bottom button.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      // A reflection plans a day too: past the free days, it needs Pro.
      if (!await ensureCanPlan(context, ref, widget.date) && mounted) context.pop();
    });
    _journal.day(widget.date).then((d) {
      if (!mounted) return;
      _freeWrite.text = d?.freeWrite ?? '';
      setState(() => _freeWriteLoaded = true);
    });
  }

  @override
  void dispose() {
    _freeWriteDebounce?.cancel();
    _saveDrafts();
    _saveFreeWrite();
    for (final c in _drafts.values) {
      c.dispose();
    }
    _freeWrite.dispose();
    super.dispose();
  }

  /// Save any text typed in the prompt fields as entries.
  Future<void> _saveDrafts() async {
    for (final entry in _drafts.entries) {
      final text = entry.value.text.trim();
      if (text.isEmpty) continue;
      entry.value.clear();
      final isDecision = entry.key == EntryKind.decision;
      await _journal.addEntry(
          date: widget.date,
          kind: entry.key,
          body: text,
          goalId: await _defaultGoalId(),
          longTerm: isDecision ? _longTerm : null);
      if (isDecision) _longTerm = null;
    }
  }

  Future<int?> _defaultGoalId() async {
    final goals = await _goals.activeGoals();
    return goals.length == 1 ? goals.first.id : null;
  }

  Future<void> _saveFreeWrite() async {
    if (!_freeWriteLoaded) return;
    await _journal.setFreeWrite(widget.date, _freeWrite.text);
  }

  Future<void> _next() async {
    if (_step == 1) await _saveDrafts();
    if (_step < _stepCount - 1) {
      setState(() => _step++);
    } else {
      await _finish();
    }
  }

  Future<void> _finish() async {
    await _saveDrafts();
    await _saveFreeWrite();
    await _journal.markReflected(widget.date);
    final entries = await _journal.entriesForDay(widget.date);
    final mode = ref.read(settingsProvider).valueOrNull?.reflectionMode ?? ReflectionMode.prompts;
    Analytics.track('reflection_completed', {
      'mode': mode.name,
      'learnings': entries.where((e) => e.kind == EntryKind.learning).length,
      'mistakes': entries.where((e) => e.kind == EntryKind.mistake).length,
      'improvements': entries.where((e) => e.kind == EntryKind.improvement).length,
      'decisions': entries.where((e) => e.kind == EntryKind.decision).length,
      'mood_logged': (await _journal.day(widget.date))?.mood != null,
    });
    unawaited(ref.read(reviewServiceProvider).recordMeaningfulAction());
    if (!mounted) return;
    showSnack(context, context.l10n.reflectSavedSnack);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final steps = [l.reflectStepCloseDay, l.reflectStepWrite, l.reflectStepTomorrow];
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
        title: Text(Dates.isToday(widget.date) ? l.reflectTitleToday : Dates.dayLabel(widget.date)),
        actions: [if (_step == 1) _ModeToggle()],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: _StepBar(
                  steps: steps,
                  current: _step,
                  onTap: (i) async {
                    if (_step == 1) await _saveDrafts();
                    setState(() => _step = i);
                  }),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: switch (_step) {
                  0 => _CloseDayStep(key: const ValueKey(0), date: widget.date, tomorrow: _tomorrow),
                  1 => _WriteStep(
                      key: const ValueKey(1),
                      date: widget.date,
                      drafts: _drafts,
                      longTerm: _longTerm,
                      onLongTerm: (v) => setState(() => _longTerm = v),
                      freeWrite: _freeWrite,
                      freeWriteLoaded: _freeWriteLoaded,
                      onFreeWriteChanged: () {
                        _freeWriteDebounce?.cancel();
                        _freeWriteDebounce = Timer(const Duration(milliseconds: 600), _saveFreeWrite);
                      },
                    ),
                  _ => _TomorrowStep(key: const ValueKey(2), date: widget.date, tomorrow: _tomorrow),
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: PrimaryButton(
                label: _step == _stepCount - 1 ? l.reflectFinish : l.reflectNext,
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({required this.steps, required this.current, required this.onTap});
  final List<String> steps;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < steps.length; i++)
          Expanded(
            child: GestureDetector(
              onTap: () => onTap(i),
              child: Padding(
                padding: EdgeInsets.only(right: i == steps.length - 1 ? 0 : 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: i <= current ? AppColors.kiwi400 : AppColors.borderSubtle,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(steps[i],
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: i == current ? FontWeight.w600 : FontWeight.w400,
                          color: i == current ? AppColors.content : AppColors.contentTertiary,
                        )),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ModeToggle extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(settingsProvider).valueOrNull?.reflectionMode ?? ReflectionMode.prompts;
    final next = mode == ReflectionMode.prompts ? ReflectionMode.freeWrite : ReflectionMode.prompts;
    return TextButton(
      onPressed: () => ref.read(settingsRepoProvider).update((s) => s.copyWith(reflectionMode: next)),
      child: Text(mode == ReflectionMode.prompts
          ? context.l10n.reflectModeFreeWrite
          : context.l10n.reflectModePrompts),
    );
  }
}

// --- Step 1: close the day ---

class _CloseDayStep extends ConsumerWidget {
  const _CloseDayStep({super.key, required this.date, required this.tomorrow});
  final String date;
  final String tomorrow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(dayTasksProvider(date)).valueOrNull ?? [];
    final open = tasks.where((t) => t.status == TaskStatus.open).toList();
    final done = tasks.where((t) => t.status == TaskStatus.done).toList();
    final repo = ref.read(taskRepoProvider);
    final l = context.l10n;
    final total = tasks.where((t) => t.status != TaskStatus.dropped).length;
    final focusDone = done.where((t) => t.isFocus).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      children: [
        _MoodCheck(date: date),
        const SizedBox(height: 28),
        Text(
          done.isEmpty && open.isEmpty
              ? l.reflectNoTasks
              : [
                  l.reflectDoneOfTotal(done.length, total),
                  if (focusDone > 0) l.reflectFocusDone(focusDone),
                ].join(' · '),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          open.isEmpty ? l.reflectAllClosed : l.reflectOpenTasksHelp,
          style: const TextStyle(color: AppColors.contentSecondary, height: 1.5),
        ),
        const SizedBox(height: 16),
        for (final t in open)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: KinwiiCard(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (t.isFocus)
                        const Padding(
                          padding: EdgeInsets.only(right: 6),
                          child: Icon(Icons.star_rounded, size: 16, color: AppColors.kiwi500),
                        ),
                      Expanded(child: Text(t.title, style: const TextStyle(fontSize: 15))),
                      if (t.carryCount > 0)
                        TagChip(l.reflectCarriedTimes(t.carryCount),
                            background: AppColors.mistakeBg, color: AppColors.mistake),
                    ],
                  ),
                  Wrap(
                    children: [
                      TextButton.icon(
                        onPressed: () => repo.setDone(t, true),
                        icon: const Icon(Icons.check, size: 18),
                        label: Text(l.reflectTaskDone),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          repo.moveTo(t, tomorrow);
                          Analytics.track('task_carried');
                        },
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        label: Text(l.reflectTaskTomorrow),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final reason = await promptText(context,
                              title: l.reflectDropTitle, hint: l.reflectDropHint, action: l.reflectTaskDrop);
                          if (reason != null) await repo.drop(t, reason: reason);
                        },
                        icon: const Icon(Icons.close, size: 18),
                        label: Text(l.reflectTaskDrop),
                        style: TextButton.styleFrom(foregroundColor: AppColors.contentSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        if (done.isNotEmpty) ...[
          const SizedBox(height: 8),
          SectionLabel(l.reflectDoneToday),
          for (final t in done)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.check_box, size: 18, color: AppColors.kiwi400),
                  const SizedBox(width: 10),
                  Expanded(child: Text(t.title, style: const TextStyle(color: AppColors.contentSecondary))),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

// --- Step 2: write ---

class _WriteStep extends ConsumerWidget {
  const _WriteStep({
    super.key,
    required this.date,
    required this.drafts,
    required this.longTerm,
    required this.onLongTerm,
    required this.freeWrite,
    required this.freeWriteLoaded,
    required this.onFreeWriteChanged,
  });
  final String date;
  final Map<EntryKind, TextEditingController> drafts;
  final bool? longTerm;
  final ValueChanged<bool?> onLongTerm;
  final TextEditingController freeWrite;
  final bool freeWriteLoaded;
  final VoidCallback onFreeWriteChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).valueOrNull ?? const AppSettings();
    final entries = ref.watch(dayEntriesProvider(date)).valueOrNull ?? [];

    if (settings.reflectionMode == ReflectionMode.freeWrite) {
      return _FreeWrite(
        date: date,
        controller: freeWrite,
        loaded: freeWriteLoaded,
        onChanged: onFreeWriteChanged,
        entries: entries,
      );
    }

    const kinds = _ReflectionScreenState._promptKinds;
    final l = context.l10n;
    // Settings already shows default prompts in the user's language.
    String prompt(int i) => settings.prompts[i];
    final notes = entries.where((e) => e.kind == EntryKind.note).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      children: [
        for (var i = 0; i < kinds.length; i++) ...[
          Row(
            children: [
              Icon(kinds[i].icon, size: 18, color: kinds[i].color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(prompt(i), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final e in entries.where((e) => e.kind == kinds[i]))
            Padding(padding: const EdgeInsets.only(bottom: 8), child: EntryCard(entry: e)),
          _DraftField(
            controller: drafts[kinds[i]]!,
            hint: switch (kinds[i]) {
              EntryKind.learning => l.reflectHintLearning,
              EntryKind.mistake => l.reflectHintMistake,
              EntryKind.decision => l.reflectHintDecision,
              _ => l.reflectHintImprovement,
            },
            onAdd: () async {
              final text = drafts[kinds[i]]!.text.trim();
              if (text.isEmpty) return;
              drafts[kinds[i]]!.clear();
              final goals = ref.read(activeGoalsProvider).valueOrNull ?? [];
              await ref.read(journalRepoProvider).addEntry(
                    date: date,
                    kind: kinds[i],
                    body: text,
                    goalId: goals.length == 1 ? goals.first.id : null,
                    longTerm: kinds[i] == EntryKind.decision ? longTerm : null,
                  );
              if (kinds[i] == EntryKind.decision) onLongTerm(null);
            },
          ),
          if (kinds[i] == EntryKind.decision) ...[
            const SizedBox(height: 4),
            LongTermChoice(value: longTerm, onChanged: onLongTerm),
          ],
          const SizedBox(height: 28),
        ],
        if (notes.isNotEmpty) ...[
          SectionLabel(l.reflectNotesToday),
          for (final e in notes)
            Padding(padding: const EdgeInsets.only(bottom: 8), child: EntryCard(entry: e)),
        ],
      ],
    );
  }
}

class _DraftField extends StatelessWidget {
  const _DraftField({required this.controller, required this.hint, required this.onAdd});
  final TextEditingController controller;
  final String hint;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        TextField(
          controller: controller,
          minLines: 3,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          style: const TextStyle(fontSize: 16, height: 1.6),
          decoration: InputDecoration(hintText: hint),
        ),
        ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) => value.text.trim().isEmpty
              ? const SizedBox(height: 8)
              : TextButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(context.l10n.reflectSaveAndAddAnother),
                ),
        ),
      ],
    );
  }
}

class _FreeWrite extends ConsumerStatefulWidget {
  const _FreeWrite({
    required this.date,
    required this.controller,
    required this.loaded,
    required this.onChanged,
    required this.entries,
  });
  final String date;
  final TextEditingController controller;
  final bool loaded;
  final VoidCallback onChanged;
  final List<Entry> entries;

  @override
  ConsumerState<_FreeWrite> createState() => _FreeWriteState();
}

class _Suggestion {
  _Suggestion(this.kind, this.text);
  EntryKind kind;
  final String text;
  bool selected = true;
}

class _FreeWriteState extends ConsumerState<_FreeWrite> {
  List<_Suggestion>? _suggestions;
  bool _usedAi = false;
  bool _sorting = false;

  Future<void> _sort() async {
    final text = widget.controller.text.trim();
    if (text.isEmpty) return;
    setState(() => _sorting = true);
    final result = await ref.read(aiServiceProvider).sortFreeWrite(text);
    Analytics.track('ai_used', {'job': 'sort_free_write', 'ai': result.usedAi});
    if (!mounted) return;
    setState(() {
      _sorting = false;
      _usedAi = result.usedAi;
      _suggestions = result.value.map((s) => _Suggestion(s.kind, s.text)).toList();
    });
    if (result.value.isEmpty && mounted) {
      showSnack(context, context.l10n.reflectSortNothing);
    }
  }

  Future<void> _saveSuggestions() async {
    final repo = ref.read(journalRepoProvider);
    final goals = ref.read(activeGoalsProvider).valueOrNull ?? [];
    for (final s in _suggestions!.where((s) => s.selected)) {
      await repo.addEntry(
        date: widget.date,
        kind: s.kind,
        body: s.text,
        goalId: goals.length == 1 ? goals.first.id : null,
        source: _usedAi ? EntrySource.aiSorted : EntrySource.typed,
      );
    }
    setState(() => _suggestions = null);
  }

  @override
  Widget build(BuildContext context) {
    final aiAvailable = ref.watch(aiAvailableProvider).valueOrNull ?? false;
    final l = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      children: [
        Text(l.reflectFreeWriteTitle, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(l.reflectFreeWriteSubtitle, style: const TextStyle(color: AppColors.contentSecondary)),
        const SizedBox(height: 12),
        if (widget.loaded)
          TextField(
            controller: widget.controller,
            onChanged: (_) => widget.onChanged(),
            minLines: 10,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(fontSize: 17, height: 1.65),
            decoration: InputDecoration(hintText: l.reflectFreeWriteHint),
          ),
        const SizedBox(height: 12),
        if (_suggestions == null)
          OutlinedButton.icon(
            onPressed: _sorting ? null : _sort,
            icon: _sorting
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : Icon(aiAvailable ? Icons.auto_awesome_outlined : Icons.filter_list, size: 18),
            label: Text(l.reflectSortButton),
          )
        else
          KinwiiCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _usedAi ? l.reflectSuggestedOnDevice : l.reflectSuggestedFromWords,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(l.reflectSuggestionsHelp,
                    style: const TextStyle(fontSize: 13, color: AppColors.contentSecondary)),
                const SizedBox(height: 8),
                for (final s in _suggestions!)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: s.selected,
                          onChanged: (v) => setState(() => s.selected = v ?? false),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              KindChip(s.kind, onTap: () {
                                const cycle = [
                                  EntryKind.learning,
                                  EntryKind.mistake,
                                  EntryKind.improvement,
                                  EntryKind.decision
                                ];
                                setState(() => s.kind = cycle[(cycle.indexOf(s.kind) + 1) % cycle.length]);
                              }),
                              const SizedBox(height: 4),
                              Text(s.text, style: const TextStyle(height: 1.5)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    TextButton(
                        onPressed: () => setState(() => _suggestions = null), child: Text(l.reflectDiscard)),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: _suggestions!.any((s) => s.selected) ? _saveSuggestions : null,
                      child: Text(l.reflectSaveCount(_suggestions!.where((s) => s.selected).length)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 20),
        SectionLabel(l.reflectSavedFromToday,
            trailing: TextButton.icon(
              onPressed: () => showEntrySheet(context, date: widget.date),
              icon: const Icon(Icons.add, size: 16),
              label: Text(l.reflectAdd),
            )),
        if (widget.entries.isEmpty)
          Text(l.reflectNothingYet, style: const TextStyle(color: AppColors.contentTertiary)),
        for (final e in widget.entries)
          Padding(padding: const EdgeInsets.only(bottom: 8), child: EntryCard(entry: e)),
      ],
    );
  }
}

// --- Step 3: tomorrow ---

class _TomorrowStep extends ConsumerWidget {
  const _TomorrowStep({super.key, required this.date, required this.tomorrow});
  final String date;
  final String tomorrow;

  Future<void> _makeTask(BuildContext context, WidgetRef ref, Entry improvement) async {
    final result = await ref.read(aiServiceProvider).improvementToTask(improvement.body);
    Analytics.track('ai_used', {'job': 'improvement_to_task', 'ai': result.usedAi});
    if (!context.mounted) return;
    final l = context.l10n;
    final title = await promptText(context,
        title: Dates.isToday(date) ? l.reflectTaskForTomorrow : l.reflectTaskForDay(Dates.dayLabel(tomorrow)),
        initial: result.value,
        action: l.reflectAddTask);
    if (title == null || title.isEmpty) return;
    if (!context.mounted || !await ensureCanPlan(context, ref, tomorrow)) return;

    final existing = await ref.read(taskRepoProvider).day(tomorrow);
    final focusCount = existing.where((t) => t.isFocus && t.status != TaskStatus.dropped).length;
    final id = await ref.read(taskRepoProvider).add(
          title: title,
          date: tomorrow,
          isFocus: focusCount < TaskRepository.maxFocusPerDay,
        );
    await ref.read(journalRepoProvider).linkTask(improvement.id, id);
    Analytics.track('improvement_to_task');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(dayEntriesProvider(date)).valueOrNull ?? [];
    final improvements = entries.where((e) => e.kind == EntryKind.improvement).toList();
    final tasks = ref.watch(dayTasksProvider(tomorrow)).valueOrNull ?? [];
    final weekStart = Dates.weekStartKey(Dates.parse(tomorrow));
    final pMap = priorityMap(ref.watch(prioritiesProvider(weekStart)).valueOrNull ?? []);
    final l = context.l10n;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      children: [
        Text(Dates.isToday(date) ? l.reflectSetUpTomorrowTitle : l.reflectSetUpDay(Dates.dayLabel(tomorrow)),
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(l.reflectTomorrowHelp, style: const TextStyle(color: AppColors.contentSecondary, height: 1.5)),
        const SizedBox(height: 16),
        if (improvements.isNotEmpty) ...[
          SectionLabel(l.reflectYourImprovements),
          for (final e in improvements)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: EntryCard(
                entry: e,
                trailing: e.taskId != null
                    ? const Icon(Icons.check, color: AppColors.improvement, size: 18)
                    : TextButton(
                        onPressed: () => _makeTask(context, ref, e),
                        child: Text(l.reflectMakeTask),
                      ),
              ),
            ),
          const SizedBox(height: 16),
        ],
        SectionLabel(Dates.longDayLabel(tomorrow)),
        KinwiiCard(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (tasks.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(l.reflectNothingPlanned,
                      style: const TextStyle(color: AppColors.contentSecondary)),
                ),
              for (final t in tasks) TaskTile(task: t, priority: priorityFor(t, pMap)),
              TextButton.icon(
                onPressed: () => showTaskSheet(context, ref,
                    date: tomorrow,
                    focus: tasks.where((t) => t.isFocus).length < TaskRepository.maxFocusPerDay),
                icon: const Icon(Icons.add, size: 18),
                label: Text(l.reflectAddTask),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Mood (1–5), whether you stayed steady, and what moved it. Each saves as
/// it's tapped.
class _MoodCheck extends ConsumerWidget {
  const _MoodCheck({required this.date});
  final String date;

  static const _icons = [
    Icons.sentiment_very_dissatisfied,
    Icons.sentiment_dissatisfied,
    Icons.sentiment_neutral,
    Icons.sentiment_satisfied,
    Icons.sentiment_very_satisfied,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(dayProvider(date));
    final mood = day.valueOrNull?.mood;
    final steady = day.valueOrNull?.steady;
    // Captured now: WritingField also saves in dispose(), when ref can't be used.
    final journal = ref.read(journalRepoProvider);
    final l = context.l10n;
    final labels = moodLabels(l);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.reflectMoodQuestion, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Row(
          children: [
            for (var i = 0; i < _icons.length; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: mood == i + 1,
                  label: l.reflectMoodSemantics(labels[i]),
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      journal.setMood(date, mood == i + 1 ? null : i + 1);
                      if (mood == null) Analytics.track('mood_logged');
                    },
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: mood == i + 1 ? AppColors.kiwi400 : AppColors.surfaceAlt,
                          ),
                          child: Icon(_icons[i],
                              size: 30, color: mood == i + 1 ? Colors.white : AppColors.contentSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(labels[i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: mood == i + 1 ? FontWeight.w600 : FontWeight.w400,
                              color: mood == i + 1 ? AppColors.kiwi600 : AppColors.contentTertiary,
                            )),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(l.reflectSteadyQuestion, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final (value, label) in [
              (Steadiness.yes, l.reflectSteadyYes),
              (Steadiness.mostly, l.reflectSteadyMostly),
              (Steadiness.no, l.reflectSteadyNo),
            ])
              ChoiceChip(
                label: Text(label),
                selected: steady == value,
                onSelected: (sel) => journal.setSteady(date, sel ? value : null),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (day.hasValue)
          WritingField(
            key: ValueKey('mood-note-$date'),
            initialText: day.value?.moodNote ?? '',
            minLines: 1,
            hint: l.reflectMoodNoteHint,
            onSave: (t) => journal.setMoodNote(date, t),
          ),
      ],
    );
  }
}
