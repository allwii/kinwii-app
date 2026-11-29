import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart' show onboardedNotifier;
import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/widgets/common.dart';
import '../../data/providers.dart';
import '../../data/repositories/settings_repository.dart';
import '../../services/analytics_service.dart';
import '../../services/subscription_service.dart';
import '../settings/settings_screen.dart' show importBackup;

class _Category {
  const _Category(this.id, this.label, this.icon, this.suggestions);
  final String id;
  final String label;
  final IconData icon;
  final List<String> suggestions;
}

const _categories = [
  _Category('business', 'Build a business', Icons.storefront_outlined,
      ['Get my first 10 paying customers', 'Launch my product', 'Reach \$1,000 in monthly revenue']),
  _Category('skill', 'Master a skill', Icons.school_outlined,
      ['Become conversational in Spanish', 'Ship my first app', 'Play 10 songs on guitar']),
  _Category('fitness', 'Get fit', Icons.fitness_center_outlined,
      ['Run a 10K', 'Work out 3 times a week', 'Lose 5 kg the healthy way']),
  _Category('career', 'Grow my career', Icons.work_outline,
      ['Get promoted', 'Land a new job I love', 'Lead my first big project']),
  _Category('money', 'Money', Icons.savings_outlined,
      ['Save a 3-month emergency fund', 'Pay off my credit card', 'Start investing monthly']),
  _Category('other', 'Something else', Icons.auto_awesome_outlined,
      ['Write a book', 'Build a daily writing habit', 'Finish my degree']),
];

/// Steps (0 = welcome; progress bar on 1–4).
enum _Step { welcome, category, goal, why, reflect, firstWeek, reminders, paywall }

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  _Step _step = _Step.welcome;
  _Category? _category;
  final _goal = TextEditingController();
  final _why = TextEditingController();
  String _target = Dates.key(Dates.addDays(Dates.today(), 84));
  ReflectionMode _mode = ReflectionMode.prompts;

  // First week
  List<TextEditingController> _priorities = [];
  final _firstTask = TextEditingController();
  bool _drafting = false;
  bool _usedAi = false;
  bool _committing = false;
  bool _committed = false;

  // Reminders
  TimeOfDay _morning = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _evening = const TimeOfDay(hour: 21, minute: 0);

  @override
  void initState() {
    super.initState();
    Analytics.track('onboarding_step_viewed', {'step': _step.index, 'name': _step.name});
    // If the app was closed after committing the first week, don't create
    // the goal twice: resume at the reminders step.
    ref.read(goalRepoProvider).countActive().then((count) {
      if (count > 0 && mounted) {
        setState(() {
          _committed = true;
          _step = _Step.reminders;
        });
      }
    });
  }

  @override
  void dispose() {
    _goal.dispose();
    _why.dispose();
    _firstTask.dispose();
    for (final c in _priorities) {
      c.dispose();
    }
    super.dispose();
  }

  void _go(_Step step, {bool skipped = false}) {
    Analytics.track(skipped ? 'onboarding_skipped' : 'onboarding_step_completed',
        {'step': _step.index, 'name': _step.name});
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _step = step);
    Analytics.track('onboarding_step_viewed', {'step': step.index, 'name': step.name});
    if (step == _Step.firstWeek && _priorities.isEmpty) _draftWeek();
    if (step == _Step.paywall) _offerPro();
  }

  void _back() {
    if (_step.index == 0 || _committed) return;
    setState(() => _step = _Step.values[_step.index - 1]);
  }

  Future<void> _draftWeek() async {
    setState(() => _drafting = true);
    final result = await ref.read(aiServiceProvider).draftPriorities(
          goal: _goal.text.trim(),
          why: _why.text.trim(),
          category: _category?.id,
          count: 2,
        );
    Analytics.track('ai_used', {'job': 'draft_priorities', 'ai': result.usedAi, 'where': 'onboarding'});
    if (!mounted) return;
    setState(() {
      _usedAi = result.usedAi;
      _priorities = [for (final p in result.value) TextEditingController(text: p)];
      if (_firstTask.text.isEmpty && result.value.isNotEmpty) _firstTask.text = result.value.first;
      _drafting = false;
    });
  }

  Future<void> _commit() async {
    final priorities =
        _priorities.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();
    if (priorities.isEmpty) {
      showSnack(context, 'Add at least one priority for this week.');
      return;
    }
    setState(() => _committing = true);
    final goalId = await ref.read(goalRepoProvider).create(
          title: _goal.text.trim(),
          why: _why.text,
          category: _category?.id,
          targetDate: _target,
        );
    final weekStart = Dates.weekStartKey(Dates.today());
    final weekRepo = ref.read(weekRepoProvider);
    int? firstPriorityId;
    for (final p in priorities) {
      final id = await weekRepo.addPriority(weekStart, title: p, goalId: goalId);
      firstPriorityId ??= id;
    }
    final task = _firstTask.text.trim();
    if (task.isNotEmpty) {
      await ref.read(taskRepoProvider).add(
            title: task,
            date: Dates.todayKey(),
            priorityId: firstPriorityId,
            isFocus: true,
          );
    }
    Analytics.track('aha_committed', {'priorities': priorities.length, 'ai': _usedAi});
    if (!mounted) return;
    setState(() {
      _committing = false;
      _committed = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (mounted) _go(_Step.reminders);
  }

  Future<void> _enableReminders() async {
    final notifications = ref.read(notificationServiceProvider);
    final granted = await notifications.requestPermission();
    Analytics.track('notif_permission_result', {'granted': granted, 'where': 'onboarding'});
    await ref.read(settingsRepoProvider).update((s) => s.copyWith(
          remindersConfigured: true,
          morning: s.morning.copyWith(enabled: granted, time: _morning),
          evening: s.evening.copyWith(enabled: granted, time: _evening),
          weekly: s.weekly.copyWith(enabled: granted),
        ));
    await notifications.apply(await ref.read(settingsRepoProvider).load());
    _go(_Step.paywall);
  }

  /// The Pro offer from the `onboarding_complete` placement, then into the app.
  Future<void> _offerPro() async {
    await ref.read(proStatusProvider.notifier).offerAfterOnboarding();
    if (mounted) await _finish();
  }

  Future<void> _finish() async {
    await ref.read(settingsRepoProvider).update(
        (s) => s.copyWith(onboardingComplete: true, reflectionMode: _mode));
    Analytics.track('onboarding_completed');
    onboardedNotifier.value = true;
  }

  @override
  Widget build(BuildContext context) {

    final showProgress = _step.index >= 1 && _step.index <= 4;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => _back(),
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 40,
                  child: Row(
                    children: [
                      if (_step.index > 0 && !_committed)
                        IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: _back,
                          icon: const Icon(Icons.arrow_back),
                        ),
                      if (showProgress)
                        Expanded(
                          child: Row(
                            children: [
                              for (var i = 1; i <= 4; i++)
                                Expanded(
                                  child: Container(
                                    height: 4,
                                    margin: const EdgeInsets.symmetric(horizontal: 3),
                                    decoration: BoxDecoration(
                                      color: i <= _step.index ? AppColors.kiwi400 : AppColors.borderSubtle,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: KeyedSubtree(key: ValueKey(_step), child: _body()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _body() => switch (_step) {
        _Step.welcome => _welcome(),
        _Step.category => _categoryStep(),
        _Step.goal => _goalStep(),
        _Step.why => _whyStep(),
        _Step.reflect => _reflectStep(),
        _Step.firstWeek => _firstWeekStep(),
        _Step.reminders => _remindersStep(),
        _Step.paywall => const Center(child: CircularProgressIndicator()),
      };

  Widget _title(String title, [String? subtitle]) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.headlineLarge),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(subtitle, style: const TextStyle(color: AppColors.contentSecondary, fontSize: 16, height: 1.5)),
          ],
          const SizedBox(height: 24),
        ],
      );

  Widget _welcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        const Icon(Icons.eco, size: 56, color: AppColors.kiwi400),
        const SizedBox(height: 24),
        Text('Plan your week.\nFocus your day.\nLearn from every day.',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 32, height: 1.25)),
        const SizedBox(height: 16),
        const Text(
          'Kinwii turns a big goal into what you do today, and helps you get better at it every evening.',
          style: TextStyle(fontSize: 17, height: 1.5, color: AppColors.contentSecondary),
        ),
        const SizedBox(height: 12),
        const Row(
          children: [
            Icon(Icons.lock_outline, size: 16, color: AppColors.contentTertiary),
            SizedBox(width: 6),
            Expanded(
              child: Text('Private: everything stays on your phone. No account.',
                  style: TextStyle(color: AppColors.contentTertiary)),
            ),
          ],
        ),
        const Spacer(flex: 2),
        PrimaryButton(label: 'Get started', onPressed: () => _go(_Step.category)),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () async {
            if (await importBackup(context, ref)) {
              final s = await ref.read(settingsRepoProvider).load();
              if (s.onboardingComplete) {
                onboardedNotifier.value = true;
              } else {
                await _finish();
              }
            }
          },
          child: const Text('Restore from a backup'),
        ),
      ],
    );
  }

  Widget _categoryStep() {
    return ListView(
      children: [
        _title('What are you working toward?', 'Pick the closest. You can change everything later.'),
        for (final c in _categories)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OptionTile(
              icon: c.icon,
              label: c.label,
              selected: _category == c,
              onTap: () {
                setState(() => _category = c);
                _go(_Step.goal);
              },
            ),
          ),
      ],
    );
  }

  Widget _goalStep() {
    final suggestions = _category?.suggestions ?? _categories.last.suggestions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              _title('Name your goal', 'Something you want done in about 12 weeks.'),
              TextField(
                controller: _goal,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(fontSize: 18),
                decoration: const InputDecoration(hintText: 'My goal is to…'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in suggestions)
                    ActionChip(
                      label: Text(s),
                      onPressed: () => setState(() => _goal.text = s),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.event_outlined, size: 18, color: AppColors.contentSecondary),
                  const SizedBox(width: 8),
                  Text('Target: ${Dates.shortDate(_target)}',
                      style: const TextStyle(color: AppColors.contentSecondary)),
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: Dates.parse(_target),
                        firstDate: Dates.addDays(Dates.today(), 7),
                        lastDate: Dates.addDays(Dates.today(), 730),
                      );
                      if (picked != null) setState(() => _target = Dates.key(picked));
                    },
                    child: const Text('Change'),
                  ),
                ],
              ),
            ],
          ),
        ),
        PrimaryButton(
          label: 'Continue',
          onPressed: _goal.text.trim().isEmpty ? null : () => _go(_Step.why),
        ),
      ],
    );
  }

  Widget _whyStep() {
    const options = [
      'I want to be my own boss',
      'I want to prove I can do it',
      'I want more freedom',
      'I want to feel proud of myself',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              _title('Why does it matter to you?',
                  'On hard days, your why keeps you going. We\'ll show it on your goal.'),
              TextField(
                controller: _why,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Because…'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final o in options)
                    ActionChip(label: Text(o), onPressed: () => setState(() => _why.text = o)),
                ],
              ),
            ],
          ),
        ),
        PrimaryButton(label: 'Continue', onPressed: () => _go(_Step.reflect, skipped: _why.text.trim().isEmpty)),
        TextButton(onPressed: () => _go(_Step.reflect, skipped: true), child: const Text('Skip')),
      ],
    );
  }

  Widget _reflectStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              _title('How do you like to reflect?',
                  'Each evening takes about 5 minutes. You can switch any time.'),
              _OptionTile(
                icon: Icons.checklist_rtl,
                label: 'Answer three questions',
                detail: 'What did I learn? What went wrong? What will I do differently?',
                selected: _mode == ReflectionMode.prompts,
                onTap: () => setState(() => _mode = ReflectionMode.prompts),
              ),
              const SizedBox(height: 10),
              _OptionTile(
                icon: Icons.edit_note,
                label: 'Write freely',
                detail: 'A blank page, like a journal. Kinwii pulls out your learnings, mistakes and improvements.',
                selected: _mode == ReflectionMode.freeWrite,
                onTap: () => setState(() => _mode = ReflectionMode.freeWrite),
              ),
            ],
          ),
        ),
        PrimaryButton(label: 'Continue', onPressed: () => _go(_Step.firstWeek)),
      ],
    );
  }

  Widget _firstWeekStep() {
    if (_committed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.4, end: 1),
              duration: const Duration(milliseconds: 500),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: const Icon(Icons.check_circle, size: 80, color: AppColors.kiwi400),
            ),
            const SizedBox(height: 20),
            Text('Your week is set', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            const Text('Today\'s first focus is waiting for you.',
                style: TextStyle(color: AppColors.contentSecondary)),
          ],
        ),
      );
    }
    final weekStart = Dates.weekStartKey(Dates.today());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              _title('Your first week', 'For "${_goal.text.trim()}". Edit anything.'),
              Row(
                children: [
                  Text('THIS WEEK\'S PRIORITIES · ${Dates.weekLabel(weekStart)}',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.8,
                          color: AppColors.contentTertiary)),
                  const Spacer(),
                  if (_usedAi)
                    const Icon(Icons.auto_awesome, size: 14, color: AppColors.kiwi500),
                ],
              ),
              const SizedBox(height: 10),
              if (_drafting)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              for (var i = 0; i < _priorities.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextField(
                    controller: _priorities[i],
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.flag_outlined, color: AppColors.kiwi500),
                      suffixIcon: _priorities.length > 1
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () => setState(() => _priorities.removeAt(i).dispose()),
                            )
                          : null,
                    ),
                  ),
                ),
              if (!_drafting && _priorities.length < 3)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => setState(() => _priorities.add(TextEditingController())),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add a priority'),
                  ),
                ),
              const SizedBox(height: 20),
              const Text('TODAY\'S FIRST FOCUS',
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.8,
                      color: AppColors.contentTertiary)),
              const SizedBox(height: 10),
              TextField(
                controller: _firstTask,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'The smallest next step you can do today',
                  prefixIcon: Icon(Icons.check_box_outline_blank, color: AppColors.kiwi500),
                ),
              ),
            ],
          ),
        ),
        PrimaryButton(
          label: 'Commit to this week',
          loading: _committing,
          onPressed: _drafting ? null : _commit,
        ),
      ],
    );
  }

  Widget _remindersStep() {
    Widget timeRow(String label, String detail, TimeOfDay time, ValueChanged<TimeOfDay> onChanged) {
      return ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(detail),
        trailing: OutlinedButton(
          onPressed: () async {
            final t = await showTimePicker(context: context, initialTime: time);
            if (t != null) onChanged(t);
          },
          child: Text(time.format(context)),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              _title('When should we nudge you?',
                  'A short reminder to plan, and one to reflect. That\'s the whole habit.'),
              timeRow('Plan your day', 'Pick today\'s focus', _morning, (t) => setState(() => _morning = t)),
              timeRow('Reflect', 'Learnings, mistakes, improvements', _evening,
                  (t) => setState(() => _evening = t)),
              const SizedBox(height: 8),
              const Text('Plus a weekly review reminder on Sunday evening.',
                  style: TextStyle(color: AppColors.contentTertiary)),
            ],
          ),
        ),
        PrimaryButton(label: 'Turn on reminders', onPressed: _enableReminders),
        TextButton(
          onPressed: () async {
            await ref.read(settingsRepoProvider).update((s) => s.copyWith(remindersConfigured: false));
            _go(_Step.paywall, skipped: true);
          },
          child: const Text('Not now'),
        ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.detail,
  });
  final IconData icon;
  final String label;
  final String? detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.kiwi50 : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: selected ? AppColors.kiwi400 : AppColors.borderSubtle, width: selected ? 2 : 1),
          ),
          child: Row(
            children: [
              Icon(icon, color: selected ? AppColors.kiwi600 : AppColors.contentSecondary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    if (detail != null) ...[
                      const SizedBox(height: 4),
                      Text(detail!, style: const TextStyle(color: AppColors.contentSecondary, height: 1.4)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
