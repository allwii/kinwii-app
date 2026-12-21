import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart' show onboardedNotifier;
import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/widgets/common.dart';
import '../../data/providers.dart';
import '../../data/repositories/settings_repository.dart';
import '../../l10n/l10n.dart';
import '../../services/analytics_service.dart';
import '../../services/subscription_service.dart';
import '../settings/settings_screen.dart' show importBackup;

class _Category {
  const _Category(this.id, this.icon);
  final String id;
  final IconData icon;

  String label(AppLocalizations l) => switch (id) {
        'business' => l.onboardingCategoryBusiness,
        'skill' => l.onboardingCategorySkill,
        'fitness' => l.onboardingCategoryFitness,
        'career' => l.onboardingCategoryCareer,
        'money' => l.onboardingCategoryMoney,
        _ => l.onboardingCategoryOther,
      };

  List<String> suggestions(AppLocalizations l) => switch (id) {
        'business' => [l.onboardingSuggestBusiness1, l.onboardingSuggestBusiness2, l.onboardingSuggestBusiness3],
        'skill' => [l.onboardingSuggestSkill1, l.onboardingSuggestSkill2, l.onboardingSuggestSkill3],
        'fitness' => [l.onboardingSuggestFitness1, l.onboardingSuggestFitness2, l.onboardingSuggestFitness3],
        'career' => [l.onboardingSuggestCareer1, l.onboardingSuggestCareer2, l.onboardingSuggestCareer3],
        'money' => [l.onboardingSuggestMoney1, l.onboardingSuggestMoney2, l.onboardingSuggestMoney3],
        _ => [l.onboardingSuggestOther1, l.onboardingSuggestOther2, l.onboardingSuggestOther3],
      };
}

const _categories = [
  _Category('business', Icons.storefront_outlined),
  _Category('skill', Icons.school_outlined),
  _Category('fitness', Icons.fitness_center_outlined),
  _Category('career', Icons.work_outline),
  _Category('money', Icons.savings_outlined),
  _Category('other', Icons.auto_awesome_outlined),
];

/// What gets in the way, and what Kinwii does about it: the pain asked on
/// the second screen, answered on the benefits screen after the plan.
enum _Struggle {
  busy(Icons.autorenew),
  fading(Icons.trending_down),
  midweek(Icons.event_busy_outlined),
  mistakes(Icons.replay),
  journal(Icons.notes),
  overwhelm(Icons.blur_on);

  const _Struggle(this.icon);
  final IconData icon;

  String label(AppLocalizations l) => switch (this) {
        busy => l.onboardingStruggleBusy,
        fading => l.onboardingStruggleFading,
        midweek => l.onboardingStruggleMidweek,
        mistakes => l.onboardingStruggleMistakes,
        journal => l.onboardingStruggleJournal,
        overwhelm => l.onboardingStruggleOverwhelm,
      };

  String benefit(AppLocalizations l) => switch (this) {
        busy => l.onboardingStruggleBusyBenefit,
        fading => l.onboardingStruggleFadingBenefit,
        midweek => l.onboardingStruggleMidweekBenefit,
        mistakes => l.onboardingStruggleMistakesBenefit,
        journal => l.onboardingStruggleJournalBenefit,
        overwhelm => l.onboardingStruggleOverwhelmBenefit,
      };

  String benefitDetail(AppLocalizations l) => switch (this) {
        busy => l.onboardingStruggleBusyDetail,
        fading => l.onboardingStruggleFadingDetail,
        midweek => l.onboardingStruggleMidweekDetail,
        mistakes => l.onboardingStruggleMistakesDetail,
        journal => l.onboardingStruggleJournalDetail,
        overwhelm => l.onboardingStruggleOverwhelmDetail,
      };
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
      showSnack(context, context.l10n.onboardingAddOnePriority);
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
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        const Icon(Icons.eco, size: 56, color: AppColors.kiwi400),
        const SizedBox(height: 24),
        Text(l.onboardingWelcomeTitle,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 32, height: 1.25)),
        const SizedBox(height: 16),
        Text(
          l.onboardingWelcomeBody,
          style: const TextStyle(fontSize: 17, height: 1.5, color: AppColors.contentSecondary),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(Icons.lock_outline, size: 16, color: AppColors.contentTertiary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(l.onboardingWelcomePrivacy,
                  style: const TextStyle(color: AppColors.contentTertiary)),
            ),
          ],
        ),
        const Spacer(flex: 2),
        PrimaryButton(label: l.onboardingGetStarted, onPressed: () => _go(_Step.struggles)),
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
          child: Text(l.onboardingRestoreBackup),
        ),
      ],
    );
  }

  Widget _categoryStep() {
    final l = context.l10n;
    return ListView(
      children: [
        _title(l.onboardingCategoryTitle, l.onboardingCategorySubtitle),
        for (final c in _categories)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OptionTile(
              icon: c.icon,
              label: c.label(l),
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
    final l = context.l10n;
    final suggestions = (_category ?? _categories.last).suggestions(l);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              _title(l.onboardingGoalTitle, l.onboardingGoalSubtitle),
              TextField(
                controller: _goal,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(fontSize: 18),
                decoration: InputDecoration(hintText: l.onboardingGoalHint),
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
                  Flexible(
                    child: Text(l.onboardingGoalTarget(Dates.shortDate(_target)),
                        style: const TextStyle(color: AppColors.contentSecondary)),
                  ),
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
                    child: Text(l.onboardingChange),
                  ),
                ],
              ),
            ],
          ),
        ),
        PrimaryButton(
          label: l.onboardingContinue,
          onPressed: _goal.text.trim().isEmpty ? null : () => _go(_Step.why),
        ),
      ],
    );
  }

  Widget _whyStep() {
    final l = context.l10n;
    final options = [l.onboardingWhyOption1, l.onboardingWhyOption2, l.onboardingWhyOption3, l.onboardingWhyOption4];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              _title(l.onboardingWhyTitle, l.onboardingWhySubtitle),
              TextField(
                controller: _why,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: l.onboardingWhyHint),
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
        PrimaryButton(label: l.onboardingContinue, onPressed: () => _go(_Step.reflect, skipped: _why.text.trim().isEmpty)),
        TextButton(onPressed: () => _go(_Step.reflect, skipped: true), child: Text(l.onboardingSkip)),
      ],
    );
  }

  Widget _reflectStep() {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              _title(l.onboardingReflectTitle, l.onboardingReflectSubtitle),
              _OptionTile(
                icon: Icons.checklist_rtl,
                label: l.onboardingReflectPrompts,
                detail: l.onboardingReflectPromptsDetail,
                selected: _mode == ReflectionMode.prompts,
                onTap: () => setState(() => _mode = ReflectionMode.prompts),
              ),
              const SizedBox(height: 10),
              _OptionTile(
                icon: Icons.edit_note,
                label: l.onboardingReflectFree,
                detail: l.onboardingReflectFreeDetail,
                selected: _mode == ReflectionMode.freeWrite,
                onTap: () => setState(() => _mode = ReflectionMode.freeWrite),
              ),
            ],
          ),
        ),
        PrimaryButton(label: l.onboardingContinue, onPressed: () => _go(_Step.firstWeek)),
      ],
    );
  }

  Widget _firstWeekStep() {
    final l = context.l10n;
    final weekStart = Dates.weekStartKey(Dates.today());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              _title(l.onboardingFirstWeekTitle, l.onboardingFirstWeekSubtitle(_goal.text.trim())),
              Row(
                children: [
                  Expanded(
                    child: Text(l.onboardingThisWeeksPriorities(Dates.weekLabel(weekStart)),
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.8,
                            color: AppColors.contentTertiary)),
                  ),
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
                    label: Text(l.onboardingAddPriority),
                  ),
                ),
              const SizedBox(height: 20),
              Text(l.onboardingTodaysFirstFocus,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.8,
                      color: AppColors.contentTertiary)),
              const SizedBox(height: 10),
              TextField(
                controller: _firstTask,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l.onboardingFirstTaskHint,
                  prefixIcon: const Icon(Icons.check_box_outline_blank, color: AppColors.kiwi500),
                ),
              ),
            ],
          ),
        ),
        PrimaryButton(
          label: l.onboardingCommitWeek,
          loading: _committing,
          onPressed: _drafting ? null : _commit,
        ),
      ],
    );
  }

  // ── Pain ────────────────────────────────────────────────────────────────

  Widget _strugglesStep() {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              _title(l.onboardingStrugglesTitle, l.onboardingStrugglesSubtitle),
              for (final st in _Struggle.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _OptionTile(
                    icon: st.icon,
                    label: st.label(l),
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
          label: l.onboardingContinue,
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
    final l = context.l10n;
    final many = _struggles.length > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        Text(
          _struggles.isEmpty
              ? l.onboardingMirrorNone
              : many
                  ? l.onboardingMirrorMany
                  : l.onboardingMirrorOne,
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 30, height: 1.25),
        ),
        const SizedBox(height: 16),
        Text(
          l.onboardingMirrorBody,
          style: const TextStyle(fontSize: 17, height: 1.5, color: AppColors.contentSecondary),
        ),
        const SizedBox(height: 32),
        const _Loop(),
        const SizedBox(height: 24),
        Text(
          l.onboardingMirrorLoop,
          style: const TextStyle(fontSize: 15, height: 1.5, color: AppColors.contentSecondary),
        ),
        const Spacer(flex: 2),
        PrimaryButton(label: l.onboardingBuildPlan, onPressed: () => _go(_Step.category)),
      ],
    );
  }

  // ── Climax ──────────────────────────────────────────────────────────────

  Widget _planStep() {
    final priorities =
        _priorities.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();
    final task = _firstTask.text.trim();
    final why = _why.text.trim();
    final l = context.l10n;
    final cards = <Widget>[
      _PlanCard(
        icon: Icons.flag,
        label: l.onboardingPlanGoalLabel(L10n.upper(Dates.shortDate(_target))),
        title: _goal.text.trim(),
        detail: why.isEmpty ? null : l.onboardingPlanBecause(why),
        highlight: true,
      ),
      _PlanCard(
        icon: Icons.view_week_outlined,
        label: l.onboardingPlanThisWeek,
        lines: priorities,
      ),
      if (task.isNotEmpty)
        _PlanCard(icon: Icons.check_box_outline_blank, label: l.onboardingPlanTodaysFocus, title: task),
      _PlanCard(
        icon: Icons.nightlight_outlined,
        label: l.onboardingPlanTonight,
        title: l.onboardingPlanReflectTitle,
        detail: l.onboardingPlanReflectDetail,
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
                child: Text(l.onboardingPlanReady,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 30)),
              ),
              const SizedBox(height: 8),
              _Appear(
                delay: 100,
                child: Text(l.onboardingPlanReadySubtitle,
                    style: const TextStyle(color: AppColors.contentSecondary, fontSize: 16, height: 1.5)),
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
          child: PrimaryButton(label: l.onboardingContinue, onPressed: () => _go(_Step.benefits)),
        ),
      ],
    );
  }

  // ── Benefits ────────────────────────────────────────────────────────────

  Widget _benefitsStep() {
    final l = context.l10n;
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
                _struggles.isEmpty ? l.onboardingBenefitsTitleDefault : l.onboardingBenefitsTitle,
                _struggles.isEmpty ? null : l.onboardingBenefitsSubtitle,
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
                              Text(st.label(l),
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.contentTertiary,
                                      decoration: TextDecoration.lineThrough)),
                            Text(st.benefit(l),
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(st.benefitDetail(l),
                                style: const TextStyle(color: AppColors.contentSecondary, height: 1.4)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.lock_outline, size: 16, color: AppColors.contentTertiary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(l.onboardingBenefitsPrivacy,
                        style: const TextStyle(color: AppColors.contentTertiary)),
                  ),
                ],
              ),
            ],
          ),
        ),
        PrimaryButton(label: l.onboardingContinue, onPressed: () => _go(_Step.reminders)),
      ],
    );
  }

  Widget _remindersStep() {
    final l = context.l10n;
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
              _title(l.onboardingRemindersTitle, l.onboardingRemindersSubtitle),
              timeRow(l.onboardingReminderPlan, l.onboardingReminderPlanDetail, _morning, (t) => setState(() => _morning = t)),
              timeRow(l.onboardingReminderReflect, l.onboardingReminderReflectDetail, _evening,
                  (t) => setState(() => _evening = t)),
              const SizedBox(height: 8),
              Text(l.onboardingRemindersWeekly,
                  style: const TextStyle(color: AppColors.contentTertiary)),
            ],
          ),
        ),
        PrimaryButton(label: l.onboardingTurnOnReminders, onPressed: _enableReminders),
        TextButton(
          onPressed: () async {
            await ref.read(settingsRepoProvider).update((s) => s.copyWith(remindersConfigured: false));
            _go(_Step.paywall, skipped: true);
          },
          child: Text(l.onboardingNotNow),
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
    final l = context.l10n;
    final steps = [
      (Icons.view_week_outlined, l.onboardingLoopPlan),
      (Icons.bolt_outlined, l.onboardingLoopDo),
      (Icons.nightlight_outlined, l.onboardingLoopReflect),
      (Icons.trending_up, l.onboardingLoopImprove),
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
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
