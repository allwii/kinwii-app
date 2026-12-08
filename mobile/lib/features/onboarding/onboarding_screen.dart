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

/// What gets in the way, and what Kinwii does about it: the pain asked on
/// the second screen, answered on the benefits screen after the plan.
enum _Struggle {
  busy('Busy, but not getting anywhere', Icons.autorenew,
      'Three focus tasks a day', 'Each one tied to a weekly priority, so busy work turns into progress.'),
  fading('My goals fade after a few weeks', Icons.trending_down,
      'Your goal in every week', 'Each week starts from your goal and why, so it never drifts out of sight.'),
  midweek('My plans fall apart midweek', Icons.event_busy_outlined,
      'Plans that bend, not break', 'Unfinished tasks move forward, and the weekly review shows what keeps slipping.'),
  mistakes('I keep repeating the same mistakes', Icons.replay,
      'Mistakes become improvements', 'Five minutes each evening turns what went wrong into tomorrow\'s task.'),
  journal('My journal is a wall of text', Icons.notes,
      'A journal you can use', 'Learnings, mistakes and improvements, sorted and searchable by goal.'),
  overwhelm('Too much to do, no idea where to start', Icons.blur_on,
      'Always know the next step', 'Pick today\'s focus from this week\'s priorities in seconds.');

  const _Struggle(this.label, this.icon, this.benefit, this.benefitDetail);
  final String label;
  final IconData icon;
  final String benefit;
  final String benefitDetail;
}

/// Pain (struggles, mirror) → setup (category … firstWeek) → climax (plan) →
/// benefits → reminders → paywall.
enum _Step { welcome, struggles, mirror, category, goal, why, reflect, firstWeek, plan, benefits, reminders, paywall }

/// Steps with a progress bar: from the first question to the first week.
const _progressSteps = [
  _Step.struggles, _Step.mirror, _Step.category, _Step.goal, _Step.why, _Step.reflect, _Step.firstWeek,
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  _Step _step = _Step.welcome;
  _Category? _category;
  final Set<_Struggle> _struggles = {};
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
    _go(_Step.plan);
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

    final progress = _progressSteps.indexOf(_step);
    final showProgress = progress >= 0;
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
                              for (var i = 0; i < _progressSteps.length; i++)
                                Expanded(
                                  child: Container(
                                    height: 4,
                                    margin: const EdgeInsets.symmetric(horizontal: 3),
                                    decoration: BoxDecoration(
                                      color: i <= progress ? AppColors.kiwi400 : AppColors.borderSubtle,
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
        _Step.struggles => _strugglesStep(),
        _Step.mirror => _mirrorStep(),
        _Step.category => _categoryStep(),
        _Step.goal => _goalStep(),
        _Step.why => _whyStep(),
        _Step.reflect => _reflectStep(),
        _Step.firstWeek => _firstWeekStep(),
        _Step.plan => _planStep(),
        _Step.benefits => _benefitsStep(),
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
        Text('Working on something hard?',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 32, height: 1.25)),
        const SizedBox(height: 16),
        const Text(
          'Kinwii turns a big goal into what you do today, and helps you get a little better every evening.',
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
        PrimaryButton(label: 'Get started', onPressed: () => _go(_Step.struggles)),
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
                label: 'Answer a few questions',
                detail: 'How was my mood? What did I learn? What went wrong? What will I do differently? What did I decide?',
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

  // ── Pain ────────────────────────────────────────────────────────────────

  Widget _strugglesStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              _title('What\'s been getting in the way?', 'Pick any that sound like you.'),
              for (final st in _Struggle.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _OptionTile(
                    icon: st.icon,
                    label: st.label,
                    selected: _struggles.contains(st),
                    trailing: _struggles.contains(st)
                        ? const Icon(Icons.check_circle, color: AppColors.kiwi500)
                        : const Icon(Icons.circle_outlined, color: AppColors.borderSubtle),
                    onTap: () => setState(() =>
                        _struggles.contains(st) ? _struggles.remove(st) : _struggles.add(st)),
                  ),
                ),
            ],
          ),
        ),
        PrimaryButton(
          label: 'Continue',
          onPressed: () {
            Analytics.track('onboarding_struggles', {
              'struggles': [for (final st in _struggles) st.name],
              'count': _struggles.length,
            });
            _go(_Step.mirror, skipped: _struggles.isEmpty);
          },
        ),
      ],
    );
  }

  Widget _mirrorStep() {
    final many = _struggles.length > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        Text(
          _struggles.isEmpty
              ? 'Hard goals don\'t fail from lack of effort.'
              : many
                  ? 'You\'re not lazy. You\'re missing a loop.'
                  : 'That\'s not a willpower problem.',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 30, height: 1.25),
        ),
        const SizedBox(height: 16),
        const Text(
          'Big goals get lost between "someday" and today. And the lessons from each day '
          'disappear unless you write them down where you\'ll use them.',
          style: TextStyle(fontSize: 17, height: 1.5, color: AppColors.contentSecondary),
        ),
        const SizedBox(height: 32),
        const _Loop(),
        const SizedBox(height: 24),
        const Text(
          'Kinwii runs this loop with you: plan the week, focus each day, reflect each evening, '
          'and carry what you learned into tomorrow.',
          style: TextStyle(fontSize: 15, height: 1.5, color: AppColors.contentSecondary),
        ),
        const Spacer(flex: 2),
        PrimaryButton(label: 'Build my plan', onPressed: () => _go(_Step.category)),
      ],
    );
  }

  // ── Climax ──────────────────────────────────────────────────────────────

  Widget _planStep() {
    final priorities =
        _priorities.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();
    final task = _firstTask.text.trim();
    final why = _why.text.trim();
    final cards = <Widget>[
      _PlanCard(
        icon: Icons.flag,
        label: 'GOAL · BY ${Dates.shortDate(_target).toUpperCase()}',
        title: _goal.text.trim(),
        detail: why.isEmpty ? null : 'Because $why',
        highlight: true,
      ),
      _PlanCard(
        icon: Icons.view_week_outlined,
        label: 'THIS WEEK',
        lines: priorities,
      ),
      if (task.isNotEmpty)
        _PlanCard(icon: Icons.check_box_outline_blank, label: 'TODAY\'S FOCUS', title: task),
      const _PlanCard(
        icon: Icons.nightlight_outlined,
        label: 'TONIGHT',
        title: '5 minutes to reflect',
        detail: 'What you learned, what went wrong, what you\'ll do differently',
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              const SizedBox(height: 16),
              _Appear(
                delay: 0,
                child: Text('Your plan is ready',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 30)),
              ),
              const SizedBox(height: 8),
              const _Appear(
                delay: 100,
                child: Text('From your goal to what you do today, in one line.',
                    style: TextStyle(color: AppColors.contentSecondary, fontSize: 16, height: 1.5)),
              ),
              const SizedBox(height: 24),
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) _Appear(delay: 300 + i * 350 - 150, child: const _Connector()),
                _Appear(delay: 300 + i * 350, child: cards[i]),
              ],
            ],
          ),
        ),
        _Appear(
          delay: 300 + cards.length * 350,
          child: PrimaryButton(label: 'Continue', onPressed: () => _go(_Step.benefits)),
        ),
      ],
    );
  }

  // ── Benefits ────────────────────────────────────────────────────────────

  Widget _benefitsStep() {
    // What they told us first; the core three when they picked nothing.
    final shown = _struggles.isNotEmpty
        ? [for (final st in _Struggle.values) if (_struggles.contains(st)) st]
        : [_Struggle.busy, _Struggle.mistakes, _Struggle.journal];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              _title(
                _struggles.isEmpty ? 'What changes from today' : 'What changes for you',
                _struggles.isEmpty ? null : 'You told us what gets in the way. Here\'s what Kinwii does about it.',
              ),
              for (final st in shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.kiwi50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(st.icon, color: AppColors.kiwi600, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_struggles.isNotEmpty)
                              Text(st.label,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.contentTertiary,
                                      decoration: TextDecoration.lineThrough)),
                            Text(st.benefit,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(st.benefitDetail,
                                style: const TextStyle(color: AppColors.contentSecondary, height: 1.4)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              const Row(
                children: [
                  Icon(Icons.lock_outline, size: 16, color: AppColors.contentTertiary),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text('All of it stays on your phone.',
                        style: TextStyle(color: AppColors.contentTertiary)),
                  ),
                ],
              ),
            ],
          ),
        ),
        PrimaryButton(label: 'Continue', onPressed: () => _go(_Step.reminders)),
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
    this.trailing,
  });
  final Widget? trailing;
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
              if (trailing != null) ...[const SizedBox(width: 10), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Plan → Do → Reflect → Improve, as a row of steps.
class _Loop extends StatelessWidget {
  const _Loop();

  @override
  Widget build(BuildContext context) {
    const steps = [
      (Icons.view_week_outlined, 'Plan'),
      (Icons.bolt_outlined, 'Do'),
      (Icons.nightlight_outlined, 'Reflect'),
      (Icons.trending_up, 'Improve'),
    ];
    return Row(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0)
            const Padding(
              padding: EdgeInsets.only(bottom: 26), // level with the circles, not the labels
              child: Icon(Icons.chevron_right, size: 18, color: AppColors.contentTertiary),
            ),
          Expanded(
            child: _Appear(
              delay: 200 + i * 180,
              child: Column(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(color: AppColors.kiwi50, shape: BoxShape.circle),
                    child: Icon(steps[i].$1, color: AppColors.kiwi600),
                  ),
                  const SizedBox(height: 8),
                  Text(steps[i].$2,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// One layer of the plan reveal.
class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.icon,
    required this.label,
    this.title,
    this.detail,
    this.lines = const [],
    this.highlight = false,
  });
  final IconData icon;
  final String label;
  final String? title;
  final String? detail;
  final List<String> lines;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlight ? AppColors.kiwi50 : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: highlight ? AppColors.kiwi400 : AppColors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.kiwi600),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.8,
                        color: AppColors.contentTertiary)),
                const SizedBox(height: 4),
                if (title != null)
                  Text(title!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.3)),
                for (final l in lines)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text('• $l', style: const TextStyle(fontSize: 15, height: 1.4)),
                  ),
                if (detail != null) ...[
                  const SizedBox(height: 4),
                  Text(detail!, style: const TextStyle(color: AppColors.contentSecondary, height: 1.4)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Connector extends StatelessWidget {
  const _Connector();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 25),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Container(width: 2, height: 14, color: AppColors.kiwi400),
        ),
      );
}

/// Fades and slides its child in after [delay] ms.
class _Appear extends StatefulWidget {
  const _Appear({required this.delay, required this.child});
  final int delay;
  final Widget child;

  @override
  State<_Appear> createState() => _AppearState();
}

class _AppearState extends State<_Appear> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  late final _curve = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _curve,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.12), end: Offset.zero).animate(_curve),
          child: widget.child,
        ),
      );
}
