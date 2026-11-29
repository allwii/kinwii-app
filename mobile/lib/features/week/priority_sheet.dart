import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/week_repository.dart';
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
          showSnack(context,
              'Keep it to ${WeekRepository.maxPriorities} priorities a week. Fewer is better.');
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.priority == null ? 'New weekly priority' : 'Edit priority',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        const Text('An outcome you can finish this week.',
            style: TextStyle(color: AppColors.contentSecondary)),
        const SizedBox(height: 16),
        if (goals.isNotEmpty) ...[
          const SectionLabel('For goal'),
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
                label: const Text('No goal'),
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
          decoration: const InputDecoration(hintText: 'e.g. Ship the landing page'),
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
                label: const Text('Suggest priorities'),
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
          decoration: const InputDecoration(
              labelText: 'Done looks like… (optional)',
              hintText: 'e.g. Live with pricing and a signup form'),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            if (widget.priority != null)
              TextButton(
                onPressed: () async {
                  final ok = await confirm(context,
                      title: 'Delete this priority?',
                      message: 'Tasks linked to it are kept.');
                  if (!ok) return;
                  await ref.read(weekRepoProvider).deletePriority(widget.priority!.id);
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
