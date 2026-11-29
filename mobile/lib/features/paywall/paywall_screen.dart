import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/providers.dart';
import '../../services/analytics_service.dart';
import '../../services/subscription_service.dart';

/// Pro paywall. Shown after onboarding's first-week step, when adding a
/// second goal, and from Pro-only features. Always dismissible.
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
  bool _annual = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Analytics.track('paywall_shown', {'trigger': widget.trigger});
    SubscriptionNotifier.currentOffering().then((o) {
      if (mounted) setState(() => _offering = o);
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

  String? _trialText(Package? p) {
    final intro = p?.storeProduct.introductoryPrice;
    if (intro == null || intro.price != 0) return null;
    final unit = switch (intro.periodUnit) {
      PeriodUnit.day => 'day',
      PeriodUnit.week => 'week',
      PeriodUnit.month => 'month',
      PeriodUnit.year => 'year',
      _ => 'day',
    };
    final n = intro.periodNumberOfUnits;
    return '$n-$unit${n == 1 ? '' : 's'} free trial';
  }

  Future<void> _buy() async {
    final package = _package;
    if (package == null) {
      showSnack(context, 'Subscriptions aren\'t available right now. Please try later.');
      return;
    }
    setState(() => _busy = true);
    try {
      final pro = await ref.read(isProProvider.notifier).purchase(package);
      if (pro) {
        Analytics.track('trial_started', {'trigger': widget.trigger, 'annual': _annual});
        _close();
      }
    } catch (_) {
      if (mounted) showSnack(context, 'Purchase failed. You haven\'t been charged.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    try {
      final pro = await ref.read(isProProvider.notifier).restore();
      if (!mounted) return;
      showSnack(context, pro ? 'Pro restored.' : 'No purchases found.');
      if (pro) _close();
    } catch (_) {
      if (mounted) showSnack(context, 'Could not restore purchases.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final aiAvailable = ref.watch(aiAvailableProvider).valueOrNull ?? false;
    final trial = _trialText(_package);
    final monthly = _offering?.monthly?.storeProduct.priceString;
    final annual = _offering?.annual?.storeProduct.priceString;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(icon: const Icon(Icons.close), onPressed: _busy ? null : _close),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  const Icon(Icons.workspace_premium, size: 48, color: AppColors.kiwi500),
                  const SizedBox(height: 16),
                  Text('Keep your momentum',
                      textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineLarge),
                  const SizedBox(height: 8),
                  const Text(
                    'Free covers the full daily loop for one goal. Pro helps you see the patterns.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.contentSecondary, height: 1.5),
                  ),
                  const SizedBox(height: 28),
                  const _Benefit(Icons.flag_outlined, 'Up to 3 goals',
                      'Work on a business, a skill and your health at once.'),
                  const _Benefit(Icons.insights_outlined, 'Weekly insights',
                      'See which tasks keep getting pushed and how each goal is trending.'),
                  const _Benefit(Icons.edit_note, 'Your own reflection prompts',
                      'Ask yourself the questions that matter to you.'),
                  if (aiAvailable)
                    const _Benefit(Icons.auto_awesome_outlined, 'On-device AI summaries',
                        'A private summary of your week and the mistakes that repeat.'),
                  const SizedBox(height: 20),
                  if (_offering != null) ...[
                    _PlanOption(
                      title: 'Yearly',
                      price: annual == null ? '' : '$annual / year',
                      selected: _annual,
                      badge: 'Best value',
                      onTap: () => setState(() => _annual = true),
                    ),
                    const SizedBox(height: 10),
                    _PlanOption(
                      title: 'Monthly',
                      price: monthly == null ? '' : '$monthly / month',
                      selected: !_annual,
                      onTap: () => setState(() => _annual = false),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 4),
              child: PrimaryButton(
                label: trial == null ? 'Continue' : 'Start $trial',
                loading: _busy,
                onPressed: _buy,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(onPressed: _busy ? null : _close, child: const Text('Not now')),
                TextButton(onPressed: _busy ? null : _restore, child: const Text('Restore')),
                TextButton(
                  onPressed: () => launchUrl(Uri.parse('https://kinwii.com/terms')),
                  child: const Text('Terms'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit(this.icon, this.title, this.body);
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppColors.kiwi50, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: AppColors.kiwi600, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 2),
                Text(body, style: const TextStyle(color: AppColors.contentSecondary, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanOption extends StatelessWidget {
  const _PlanOption({
    required this.title,
    required this.price,
    required this.selected,
    required this.onTap,
    this.badge,
  });
  final String title;
  final String price;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return InkWell(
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
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? AppColors.kiwi500 : AppColors.contentTertiary),
            const SizedBox(width: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            if (badge != null) ...[
              const SizedBox(width: 8),
              TagChip(badge!),
            ],
            const Spacer(),
            Text(price, style: const TextStyle(color: AppColors.contentSecondary)),
          ],
        ),
      ),
    );
  }
}
