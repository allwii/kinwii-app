import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/plan_limits.dart';
import '../../data/providers.dart';
import '../../services/analytics_service.dart';
import '../../services/subscription_service.dart';
import 'pro_widgets.dart';

const termsUrl = 'https://kinwii.com/terms';
const privacyUrl = 'https://kinwii.com/privacy';

/// The Pro paywall: shown after onboarding, at the free plan's limits (a
/// second goal, an 11th planning day), and from Settings. Always closable.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key, required this.trigger, this.onDone});
  final String trigger;

  /// Called instead of popping (used inside onboarding).
  final VoidCallback? onDone;

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  Offering? _offering;
  bool _loaded = false;
  bool _annual = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Analytics.track('paywall_shown', {'trigger': widget.trigger});
    ProAccess.currentOffering().then((o) {
      if (mounted) {
        setState(() {
          _offering = o;
          _loaded = true;
        });
      }
    });
  }

  void _close() {
    if (widget.onDone != null) {
      widget.onDone!();
    } else {
      context.pop();
    }
  }

  Package? get _package => _annual ? _offering?.annual : _offering?.monthly;

  /// "Save 40%" from the yearly price against twelve months.
  String? get _yearlySaving {
    final monthly = _offering?.monthly?.storeProduct.price;
    final annual = _offering?.annual?.storeProduct.price;
    if (monthly == null || annual == null || monthly == 0) return null;
    final pct = ((1 - annual / (monthly * 12)) * 100).round();
    return pct >= 5 ? 'Save $pct%' : null;
  }

  (String, String) get _headline => switch (widget.trigger) {
        'goal_limit' => (
            'Work on more than one goal',
            'The free plan focuses on one goal. Pro lets you pursue up to three at once.',
          ),
        'planning_limit' => (
            'Keep your momentum going',
            'You\'ve used your ${PlanLimits.freePlanningDays} free planning days. Pro keeps every day open.',
          ),
        _ => (
            'Turn every goal into real progress',
            'More goals, unlimited planning days, and insights from your reflections.',
          ),
      };

  Future<void> _buy() async {
    final package = _package;
    if (package == null) {
      showSnack(context,
          'Plans can\'t be loaded right now. Check your connection and try again.');
      return;
    }
    setState(() => _busy = true);
    try {
      final pro = await ref.read(proStatusProvider.notifier).purchase(package);
      if (pro) {
        Analytics.track(
            'subscribed', {'trigger': widget.trigger, 'annual': _annual});
        _close();
      }
    } catch (_) {
      if (mounted) {
        showSnack(
            context, 'Purchase didn\'t go through. You haven\'t been charged.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    try {
      final pro = await ref.read(proStatusProvider.notifier).restore();
      if (!mounted) return;
      showSnack(
          context,
          pro
              ? 'Kinwii Pro is restored.'
              : 'No Kinwii Pro purchase found for this account.');
      if (pro) _close();
    } catch (_) {
      if (mounted) {
        showSnack(context, 'Couldn\'t restore purchases. Try again later.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final aiAvailable = ref.watch(aiAvailableProvider).valueOrNull ?? false;
    final (title, subtitle) = _headline;
    final monthly = _offering?.monthly?.storeProduct;
    final annual = _offering?.annual?.storeProduct;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: _busy ? null : _close,
                      icon: const Icon(Icons.close),
                      style: IconButton.styleFrom(
                          backgroundColor: AppColors.surfaceAlt),
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Header card.
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Stack(
                      children: [
                        const Positioned.fill(child: ProBackground()),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const ProEyebrow('Kinwii Pro'),
                              const SizedBox(height: 8),
                              Text(title,
                                  style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      height: 1.2)),
                              const SizedBox(height: 8),
                              Text(subtitle,
                                  style: TextStyle(
                                      fontSize: 16,
                                      height: 1.45,
                                      color: Colors.white
                                          .withValues(alpha: 0.88))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      children: [
                        for (final b
                            in ProBenefit.visible(aiAvailable: aiAvailable))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color:
                                        ProStyle.green.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Icon(b.icon,
                                      size: 18, color: ProStyle.deep),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(b.title,
                                      style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600)),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // The plans stay in view with the button, as on Apple's own sheet.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  if (!_loaded)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  else if (_offering == null)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Plans can\'t be loaded right now. Check your connection and try again.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.contentSecondary),
                      ),
                    )
                  else ...[
                    if (annual != null)
                      _PlanOption(
                        title: 'Yearly',
                        price: annual.priceString,
                        period: 'year',
                        detail: annual.pricePerMonthString == null
                            ? null
                            : '${annual.pricePerMonthString} / month',
                        badge: _yearlySaving,
                        selected: _annual,
                        onTap: () => setState(() => _annual = true),
                      ),
                    const SizedBox(height: 10),
                    if (monthly != null)
                      _PlanOption(
                        title: 'Monthly',
                        price: monthly.priceString,
                        period: 'month',
                        selected: !_annual,
                        onTap: () => setState(() => _annual = false),
                      ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _busy || _package == null ? null : _buy,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ProStyle.deep,
                    shape: const StadiumBorder(),
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Text('Continue'),
                ),
              ),
            ),
            const Text('Cancel anytime in your App Store settings.',
                style:
                    TextStyle(fontSize: 12, color: AppColors.contentTertiary)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _link('Restore', _busy ? null : _restore),
                _dot(),
                _link('Terms', () => launchUrl(Uri.parse(termsUrl))),
                _dot(),
                _link('Privacy', () => launchUrl(Uri.parse(privacyUrl))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _link(String label, VoidCallback? onTap) => TextButton(
        onPressed: onTap,
        style:
            TextButton.styleFrom(foregroundColor: AppColors.contentSecondary),
        child: Text(label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      );

  Widget _dot() =>
      const Text('·', style: TextStyle(color: AppColors.contentTertiary));
}

class _PlanOption extends StatelessWidget {
  const _PlanOption({
    required this.title,
    required this.price,
    required this.period,
    required this.selected,
    required this.onTap,
    this.detail,
    this.badge,
  });
  final String title;
  final String price;
  final String period;
  final String? detail;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? ProStyle.green.withValues(alpha: 0.06) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? ProStyle.deep : AppColors.borderSubtle,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(selected ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: selected ? ProStyle.deep : AppColors.contentTertiary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(title,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                        if (badge != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: const ShapeDecoration(
                                color: ProStyle.deep, shape: StadiumBorder()),
                            child: Text(badge!,
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white)),
                          ),
                        ],
                      ],
                    ),
                    if (detail != null)
                      Text(detail!,
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.contentSecondary)),
                  ],
                ),
              ),
              Text('$price / $period',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
