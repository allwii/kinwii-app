import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/plan_limits.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';
import '../../services/subscription_service.dart';

/// Pro's colours: Kinwii's kiwi green deepening to forest, with a lime accent.
class ProStyle {
  ProStyle._();
  static const green = Color(0xFF3A8524);
  static const deep = Color(0xFF2F7A3A);
  static const forest = Color(0xFF1E5C45);
  static const lime = Color(0xFFD9F99D);
}

/// What Pro unlocks.
enum ProBenefit {
  goals(Icons.flag_outlined),
  days(Icons.all_inclusive),
  routines(Icons.repeat),
  insights(Icons.insights_outlined),
  prompts(Icons.edit_note),
  ai(Icons.auto_awesome_outlined);

  const ProBenefit(this.icon);
  final IconData icon;

  /// The feature's name, short enough for a small tile.
  String shortTitle(AppLocalizations l) => switch (this) {
        goals => l.proBenefitGoalsShort,
        days => l.proBenefitDaysShort,
        routines => l.proBenefitRoutinesShort,
        insights => l.proBenefitInsightsShort,
        prompts => l.proBenefitPromptsShort,
        ai => l.proBenefitAiShort,
      };

  /// One line on what the feature gives.
  String title(AppLocalizations l) => switch (this) {
        goals => l.proBenefitGoals,
        days => l.proBenefitDays,
        routines => l.proBenefitRoutines,
        insights => l.proBenefitInsights,
        prompts => l.proBenefitPrompts,
        ai => l.proBenefitAi,
      };

  /// AI summaries are only listed on phones that can run them.
  static List<ProBenefit> visible({required bool aiAvailable}) =>
      values.where((b) => b != ai || aiAvailable).toList();
}

/// Kiwi green to forest, with faint rings in the corner.
class ProBackground extends StatelessWidget {
  const ProBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [ProStyle.green, ProStyle.deep, ProStyle.forest],
              ),
            ),
          ),
        ),
        Positioned(right: -110, top: -110, child: _ring(220, 0.12)),
        Positioned(right: -170, top: -170, child: _ring(320, 0.08)),
      ],
    );
  }

  Widget _ring(double size, double opacity) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: opacity)),
        ),
      );
}

class ProEyebrow extends StatelessWidget {
  const ProEyebrow(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        L10n.upper(text),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
          color: ProStyle.lime,
        ),
      );
}

/// The mark on what Pro adds: an upgrade, not a padlock.
class ProBadge extends StatelessWidget {
  const ProBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: const ShapeDecoration(
          shape: StadiumBorder(),
          gradient: LinearGradient(colors: [ProStyle.green, ProStyle.forest]),
        ),
        child: const Text('PRO',
            style: TextStyle(
                fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.6, color: Colors.white)),
      );
}

/// The Pro features as small glass tiles, each named underneath.
class ProBenefitIcons extends StatelessWidget {
  const ProBenefitIcons({super.key});

  @override
  Widget build(BuildContext context) {
    // Four tiles, one row; prompts and AI summaries are listed on the paywall instead.
    final benefits =
        ProBenefit.values.where((b) => b != ProBenefit.ai && b != ProBenefit.prompts).toList();
    return LayoutBuilder(builder: (context, c) {
      const perRow = 4;
      final width = (c.maxWidth - 6 * (perRow - 1)) / perRow;
      return Wrap(
        spacing: 6,
        runSpacing: 12,
        children: [
          for (final b in benefits)
            SizedBox(
              width: width,
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                    ),
                    child: Icon(b.icon, size: 19, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    b.shortTitle(context.l10n),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }
}

/// Settings' offer for people without Pro: the whole card opens the paywall.
class ProUpsellCard extends StatelessWidget {
  const ProUpsellCard({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _ProCardFrame(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ProEyebrow('Kinwii Pro'),
                    const SizedBox(height: 6),
                    Text(l.proUpsellTitle,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white, height: 1.25)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const _ProArtwork(),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l.proUpsellBody,
            style: TextStyle(fontSize: 14, height: 1.4, color: Colors.white.withValues(alpha: 0.85)),
          ),
          const SizedBox(height: 18),
          const ProBenefitIcons(),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: const ShapeDecoration(color: Colors.white, shape: StadiumBorder()),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(l.proSeePlans,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600, color: ProStyle.forest)),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 18, color: ProStyle.forest),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Settings' card for subscribers: what they have, and until when.
class ProMemberCard extends StatelessWidget {
  const ProMemberCard({super.key, required this.status});
  final ProStatus status;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (title, detail, badge) = _describe(status, l);
    return _ProCardFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified, size: 18, color: ProStyle.lime),
              const SizedBox(width: 6),
              const ProEyebrow('Kinwii Pro'),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: ShapeDecoration(
                    color: Colors.white.withValues(alpha: 0.18), shape: const StadiumBorder()),
                child: Text(badge,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
          if (detail != null) ...[
            const SizedBox(height: 4),
            Text(detail, style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.85))),
          ],
          const SizedBox(height: 16),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.18)),
          const SizedBox(height: 14),
          Text(l.proMemberUnlocked,
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.9))),
          const SizedBox(height: 12),
          const ProBenefitIcons(),
        ],
      ),
    );
  }

  static (String, String?, String) _describe(ProStatus s, AppLocalizations l) {
    if (!s.active && s.testingUnlock) {
      return (l.proTestingTitle, l.proTestingDetail, l.proBadgeTesting);
    }
    // 'Pro' is the plan's name: never translated.
    if (!s.active) return ('Pro', null, l.proBadgeActive);
    final date = s.expires == null ? null : DateFormat.yMMMMd().format(s.expires!);
    final yearly = s.plan == ProPlan.yearly;
    final plan = yearly ? l.proYearlyPlan : l.proMonthlyPlan;
    if (s.isTrial) {
      return (
        plan,
        date == null
            ? null
            : s.willRenew
                ? (yearly ? l.proTrialRenewsYearly(date) : l.proTrialRenewsMonthly(date))
                : l.proTrialEnds(date),
        l.proBadgeTrial,
      );
    }
    return (
      plan,
      date == null ? null : (s.willRenew ? l.proRenews(date) : l.proEnds(date)),
      s.willRenew ? l.proBadgeActive : l.proBadgeEnding,
    );
  }
}

class _ProCardFrame extends StatelessWidget {
  const _ProCardFrame({required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: ProStyle.deep.withValues(alpha: 0.25), blurRadius: 18, offset: const Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            const Positioned.fill(child: ProBackground()),
            Padding(padding: const EdgeInsets.all(20), child: child),
          ],
        ),
      ),
    );
    if (onTap == null) return card;
    return _Pressable(onTap: onTap!, child: card);
  }
}

/// Shrinks slightly while pressed.
class _Pressable extends StatefulWidget {
  const _Pressable({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.98 : 1,
        duration: const Duration(milliseconds: 120),
        child: widget.child,
      ),
    );
  }
}

/// A checklist page with a sparkle: the paywall's artwork, small.
class _ProArtwork extends StatelessWidget {
  const _ProArtwork();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 62,
      height: 62,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -0.14,
            child: Container(
              width: 38,
              height: 48,
              padding: const EdgeInsets.fromLTRB(7, 9, 7, 0),
              decoration: BoxDecoration(
                color: const Color(0xFFF7FBF2),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 6, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final done in [true, true, false])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Icon(done ? Icons.check_box : Icons.check_box_outline_blank,
                              size: 8, color: ProStyle.green),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Container(
                              height: 3,
                              decoration: BoxDecoration(
                                color: const Color(0xFFBFDCAA),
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
          ),
          const Positioned(
            right: 2,
            top: 2,
            child: Icon(Icons.auto_awesome, size: 20, color: ProStyle.lime),
          ),
        ],
      ),
    );
  }
}

// --- Gates ---

const termsUrl = 'https://kinwii.com/terms';
const privacyUrl = 'https://kinwii.com/privacy';

/// Offers Pro at [placement] (a Superwall campaign decides the paywall).
/// Returns whether the user has Pro afterwards.
Future<bool> showPaywall(WidgetRef ref, ProPlacement placement) =>
    ref.read(proStatusProvider.notifier).unlock(placement);

/// Before planning [date] (adding a task, reflecting): free users get
/// [PlanLimits.freePlanningDays] days. Returns whether to go ahead.
Future<bool> ensureCanPlan(BuildContext context, WidgetRef ref, String? date) async {
  if (date == null || ref.read(isProProvider)) return true;
  if (await ref.read(planLimitsProvider).canPlan(date)) return true;
  return showPaywall(ref, ProPlacement.planningLimit);
}

/// Before adding (or reactivating) a goal: 1 active goal on the free plan,
/// unlimited on Pro.
Future<bool> ensureCanAddGoal(BuildContext context, WidgetRef ref) async {
  if (ref.read(isProProvider)) return true;
  final count = await ref.read(goalRepoProvider).countActive();
  if (count < PlanLimits.freeGoals) return true;
  return showPaywall(ref, ProPlacement.goalLimit);
}

/// Before adding (or resuming) a routine: [PlanLimits.freeRoutines] on the
/// free plan, unlimited on Pro.
Future<bool> ensureCanAddRoutine(BuildContext context, WidgetRef ref) async {
  if (ref.read(isProProvider)) return true;
  final count = await ref.read(routineRepoProvider).countActive();
  if (count < PlanLimits.freeRoutines) return true;
  return showPaywall(ref, ProPlacement.routineLimit);
}
