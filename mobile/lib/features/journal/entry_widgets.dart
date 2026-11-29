import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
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
          date: widget.date, kind: _kind, body: body, goalId: _goalId, source: widget.source);
      Analytics.track('entry_added', {'kind': _kind.name, 'source': widget.source.name});
    } else {
      await repo.updateEntry(widget.entry!.id, body: body, kind: _kind, goalId: _goalId);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(activeGoalsProvider).valueOrNull ?? [];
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
          decoration: InputDecoration(hintText: _hint(_kind)),
        ),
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
                child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
              ),
            const Spacer(),
            ElevatedButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ],
    );
  }
}

String _hint(EntryKind kind) => switch (kind) {
      EntryKind.learning => 'What did you learn or realise?',
      EntryKind.mistake => 'What went wrong? Be honest, not harsh.',
      EntryKind.improvement => 'What will you do differently?',
      EntryKind.note => 'Anything worth remembering',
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
                  if (showDate || goal != null || entry.taskId != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        [
                          if (showDate) entry.date,
                          if (goal != null) goal.title,
                          if (entry.taskId != null) 'turned into a task',
                        ].join(' · '),
                        style: TextStyle(fontSize: 12, color: entry.kind.color.withValues(alpha: 0.8)),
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
