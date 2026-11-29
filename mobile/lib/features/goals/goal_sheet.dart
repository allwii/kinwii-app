import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/widgets/common.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/goal_repository.dart';
import '../../services/analytics_service.dart';
import '../../services/subscription_service.dart';

/// Opens the new-goal sheet, or the paywall if the free limit is reached.
Future<void> startNewGoal(BuildContext context, WidgetRef ref) async {
  final count = await ref.read(goalRepoProvider).countActive();
  final isPro = ref.read(isProProvider);
  final limit = isPro ? GoalRepository.maxActivePro : GoalRepository.maxActiveFree;
  if (!context.mounted) return;
  if (count >= limit) {
    if (!isPro) {
      Analytics.track('paywall_shown', {'trigger': 'goal_limit'});
      context.push('/pro?trigger=goal_limit');
    } else {
      showSnack(context,
          'Focus on ${GoalRepository.maxActivePro} goals at a time. Complete or archive one first.');
    }
    return;
  }
  await showGoalSheet(context);
}

Future<void> showGoalSheet(BuildContext context, {Goal? goal}) =>
    showKinwiiSheet(context, _GoalSheet(goal: goal));

class _GoalSheet extends ConsumerStatefulWidget {
  const _GoalSheet({this.goal});
  final Goal? goal;

  @override
  ConsumerState<_GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends ConsumerState<_GoalSheet> {
  late final _title = TextEditingController(text: widget.goal?.title ?? '');
  late final _why = TextEditingController(text: widget.goal?.why ?? '');
  late final _success = TextEditingController(text: widget.goal?.successCriteria ?? '');
  late String _target = widget.goal?.targetDate ?? Dates.key(Dates.addDays(Dates.today(), 84));

  @override
  void dispose() {
    _title.dispose();
    _why.dispose();
    _success.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final repo = ref.read(goalRepoProvider);
    if (widget.goal == null) {
      await repo.create(
          title: title, why: _why.text, successCriteria: _success.text, targetDate: _target);
      Analytics.track('goal_created');
    } else {
      await repo.updateGoal(widget.goal!.id,
          title: title, why: _why.text, successCriteria: _success.text, targetDate: _target);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.goal == null ? 'New goal' : 'Edit goal',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        TextField(
          controller: _title,
          autofocus: widget.goal == null,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
              labelText: 'Goal', hintText: 'e.g. Get my first 10 paying customers'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _why,
          minLines: 1,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Why it matters (optional)'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _success,
          minLines: 1,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
              labelText: 'Success looks like… (optional)',
              hintText: 'How will you know you got there?'),
        ),
        const SizedBox(height: 12),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.event_outlined, color: AppColors.contentSecondary),
          title: const Text('Target date'),
          subtitle: Text(
              '${Dates.shortDate(_target)} · ${Dates.weeksUntil(_target)} weeks from now'),
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: Dates.parse(_target),
              firstDate: Dates.today(),
              lastDate: Dates.addDays(Dates.today(), 730),
            );
            if (picked != null) setState(() => _target = Dates.key(picked));
          },
        ),
        const SizedBox(height: 16),
        PrimaryButton(label: widget.goal == null ? 'Create goal' : 'Save', onPressed: _save),
      ],
    );
  }
}
