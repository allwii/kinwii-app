import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/week_repository.dart';
import '../../l10n/l10n.dart';
import '../../services/analytics_service.dart';

/// Add or edit a weekly priority.
Future<void> showPrioritySheet(
  BuildContext context, {
  required String weekStart,
  Priority? priority,
  int? goalId,
}) =>
    showKinwiiSheet(
      context,
      _PrioritySheet(weekStart: weekStart, priority: priority, goalId: priority?.goalId ?? goalId),
    );

class _PrioritySheet extends ConsumerStatefulWidget {
  const _PrioritySheet({required this.weekStart, this.priority, this.goalId});
  final String weekStart;
  final Priority? priority;
  final int? goalId;

  @override
  ConsumerState<_PrioritySheet> createState() => _PrioritySheetState();
}

class _PrioritySheetState extends ConsumerState<_PrioritySheet> {
  late final _title = TextEditingController(text: widget.priority?.title ?? '');
  late final _done = TextEditingController(text: widget.priority?.doneDefinition ?? '');
  late int? _goalId = widget.goalId;
  List<String> _suggestions = [];
  bool _suggesting = false;

  @override
  void dispose() {
    _title.dispose();
    _done.dispose();
    super.dispose();
  }

  Future<void> _suggest(Goal goal) async {
    setState(() => _suggesting = true);
    final result = await ref.read(aiServiceProvider).draftPriorities(
          goal: goal.title,
          why: goal.why,
          category: goal.category,
          count: 3,
        );
    Analytics.track('ai_used', {'job': 'draft_priorities', 'ai': result.usedAi});
    if (mounted) {
      setState(() {
        _suggestions = result.value;
        _suggesting = false;
      });
    }
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final repo = ref.read(weekRepoProvider);
    if (widget.priority == null) {
      final existing = await repo.priorities(widget.weekStart);
      if (existing.length >= WeekRepository.maxPriorities) {
        if (mounted) {
          showSnack(context, context.l10n.weekPriorityLimit(WeekRepository.maxPriorities));
        }
        return;
      }
      await repo.addPriority(widget.weekStart,
          title: title, goalId: _goalId, doneDefinition: _done.text);
    } else {
      await repo.updatePriority(widget.priority!.id,
          title: title, goalId: _goalId, doneDefinition: _done.text);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(activeGoalsProvider).valueOrNull ?? [];
    final selectedGoal = goals.where((g) => g.id == _goalId).firstOrNull;
    final l = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.priority == null ? l.weekPrioritySheetNewTitle : l.weekPrioritySheetEditTitle,
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(l.weekPrioritySheetSubtitle,
            style: const TextStyle(color: AppColors.contentSecondary)),
        const SizedBox(height: 16),
        if (goals.isNotEmpty) ...[
          SectionLabel(l.weekPriorityForGoal),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in goals)
                ChoiceChip(
                  label: Text(g.title),
                  selected: _goalId == g.id,
                  onSelected: (_) => setState(() {
                    _goalId = g.id;
                    _suggestions = [];
                  }),
                ),
              ChoiceChip(
                label: Text(l.weekPriorityNoGoal),
                selected: _goalId == null,
                onSelected: (_) => setState(() => _goalId = null),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        TextField(
          controller: _title,
          autofocus: widget.priority == null,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: l.weekPriorityTitleHint),
        ),
        if (selectedGoal != null && widget.priority == null) ...[
          const SizedBox(height: 8),
          if (_suggestions.isEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _suggesting ? null : () => _suggest(selectedGoal),
                icon: _suggesting
                    ? const SizedBox(
                        width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.auto_awesome_outlined, size: 18),
                label: Text(l.weekPrioritySuggest),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in _suggestions)
                  ActionChip(
                    label: Text(s),
                    onPressed: () => setState(() => _title.text = s),
                  ),
              ],
            ),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: _done,
          minLines: 1,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
              labelText: l.weekPriorityDoneLabel, hintText: l.weekPriorityDoneHint),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            if (widget.priority != null)
              TextButton(
                onPressed: () async {
                  final ok = await confirm(context,
                      title: l.weekPriorityDeleteTitle, message: l.weekPriorityDeleteMessage);
                  if (!ok) return;
                  await ref.read(weekRepoProvider).deletePriority(widget.priority!.id);
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text(l.weekDelete, style: const TextStyle(color: AppColors.danger)),
              ),
            const Spacer(),
            ElevatedButton(onPressed: _save, child: Text(l.weekSave)),
          ],
        ),
      ],
    );
  }
}
