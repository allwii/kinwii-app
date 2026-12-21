import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/widgets/common.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';
import '../../services/analytics_service.dart';

/// Add (entry == null) or edit a journal entry.
Future<void> showEntrySheet(
  BuildContext context, {
  Entry? entry,
  String? date,
  EntryKind kind = EntryKind.learning,
  EntrySource source = EntrySource.typed,
}) =>
    showKinwiiSheet(
      context,
      _EntrySheet(entry: entry, date: entry?.date ?? date!, kind: entry?.kind ?? kind, source: source),
    );

class _EntrySheet extends ConsumerStatefulWidget {
  const _EntrySheet({this.entry, required this.date, required this.kind, required this.source});
  final Entry? entry;
  final String date;
  final EntryKind kind;
  final EntrySource source;

  @override
  ConsumerState<_EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends ConsumerState<_EntrySheet> {
  late final _text = TextEditingController(text: widget.entry?.body ?? '');
  late EntryKind _kind = widget.kind;
  late int? _goalId = widget.entry?.goalId;
  late bool? _longTerm = widget.entry?.longTerm;
  bool _goalTouched = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final body = _text.text.trim();
    if (body.isEmpty) return;
    final repo = ref.read(journalRepoProvider);
    if (widget.entry == null) {
      await repo.addEntry(
          date: widget.date,
          kind: _kind,
          body: body,
          goalId: _goalId,
          source: widget.source,
          longTerm: _longTerm);
      Analytics.track('entry_added', {'kind': _kind.name, 'source': widget.source.name});
    } else {
      await repo.updateEntry(widget.entry!.id, body: body, kind: _kind, goalId: _goalId, longTerm: _longTerm);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(activeGoalsProvider).valueOrNull ?? [];
    final l = context.l10n;
    // New entries default to the only goal, if there's exactly one.
    if (widget.entry == null && !_goalTouched && _goalId == null && goals.length == 1) {
      _goalId = goals.first.id;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in EntryKind.values)
              KindChip(k, selected: _kind == k, onTap: () => setState(() => _kind = k)),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _text,
          autofocus: widget.entry == null,
          minLines: 4,
          maxLines: 12,
          textCapitalization: TextCapitalization.sentences,
          style: const TextStyle(fontSize: 16, height: 1.6),
          decoration: InputDecoration(hintText: _hint(l, _kind)),
        ),
        if (_kind == EntryKind.decision) ...[
          const SizedBox(height: 12),
          LongTermChoice(value: _longTerm, onChanged: (v) => setState(() => _longTerm = v)),
        ],
        if (goals.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in goals)
                ChoiceChip(
                  label: Text(g.title),
                  selected: _goalId == g.id,
                  onSelected: (sel) => setState(() {
                    _goalTouched = true;
                    _goalId = sel ? g.id : null;
                  }),
                ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            if (widget.entry != null)
              TextButton(
                onPressed: () async {
                  await ref.read(journalRepoProvider).deleteEntry(widget.entry!.id);
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text(l.journalDelete, style: const TextStyle(color: AppColors.danger)),
              ),
            const Spacer(),
            ElevatedButton(onPressed: _save, child: Text(l.journalSave)),
          ],
        ),
      ],
    );
  }
}

String _hint(AppLocalizations l, EntryKind kind) => switch (kind) {
      EntryKind.learning => l.journalHintLearning,
      EntryKind.mistake => l.journalHintMistake,
      EntryKind.improvement => l.journalHintImprovement,
      EntryKind.note => l.journalHintNote,
      EntryKind.decision => l.journalHintDecision,
    };

/// A journal entry card: kind marker, body, optional goal and task link.
class EntryCard extends ConsumerWidget {
  const EntryCard({super.key, required this.entry, this.showDate = false, this.onTap, this.trailing});
  final Entry entry;
  final bool showDate;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(activeGoalsProvider).valueOrNull ?? [];
    final goal = goals.where((g) => g.id == entry.goalId).firstOrNull;
    final l = context.l10n;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap ?? () => showEntrySheet(context, entry: entry),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: entry.kind.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(entry.kind.icon, size: 16, color: entry.kind.color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.body, style: const TextStyle(fontSize: 15, height: 1.5)),
                  if (showDate || goal != null || entry.taskId != null || entry.longTerm != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        [
                          if (entry.longTerm == true) l.journalMetaLongTerm,
                          if (entry.longTerm == false) l.journalMetaRushed,
                          if (showDate) Dates.dayLabel(entry.date),
                          if (goal != null) goal.title,
                          if (entry.taskId != null) l.journalMetaTurnedIntoTask,
                        ].join(' · '),
                        style: TextStyle(fontSize: 12, color: entry.kind.color),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

/// For a decision: was it thought through for the long term, or rushed?
class LongTermChoice extends StatelessWidget {
  const LongTermChoice({super.key, required this.value, required this.onChanged});
  final bool? value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(l.journalThoughtItThrough,
            style: const TextStyle(fontSize: 13, color: AppColors.contentSecondary)),
        ChoiceChip(
          label: Text(l.journalLongTerm),
          selected: value == true,
          onSelected: (sel) => onChanged(sel ? true : null),
        ),
        ChoiceChip(
          label: Text(l.journalRushed),
          selected: value == false,
          onSelected: (sel) => onChanged(sel ? false : null),
        ),
      ],
    );
  }
}

/// Mood labels for the 1–5 scale, in order. Also used on a day's journal page.
List<String> moodLabels(AppLocalizations l) => [
      l.reflectMoodLow,
      l.reflectMoodDown,
      l.reflectMoodOkay,
      l.reflectMoodGood,
      l.reflectMoodGreat,
    ];
