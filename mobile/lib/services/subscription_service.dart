import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:superwallkit_flutter/superwallkit_flutter.dart' hide LogLevel;
import 'package:superwallkit_flutter/superwallkit_flutter.dart' as sw show LogLevel;

import '../data/providers.dart';
import '../data/repositories/settings_repository.dart';
import '../l10n/l10n.dart';
import 'analytics_service.dart';

// Superwall public keys — pass via --dart-define (see dart_defines.json).
const _superwallIosKey = String.fromEnvironment('SUPERWALL_IOS_KEY');
const _superwallAndroidKey = String.fromEnvironment('SUPERWALL_ANDROID_KEY');

/// Local testing: --dart-define=KINWII_PRO=true treats the user as Pro.
const _forcePro = bool.fromEnvironment('KINWII_PRO');

/// The Testing section in Settings (Unlock Pro): debug builds, or a test
/// build made with --dart-define=KINWII_TESTING=true. Never in App Store builds.
const testingTools = kDebugMode || bool.fromEnvironment('KINWII_TESTING');

/// The App Store products that unlock Pro.
const proProductIds = ['kinwii_pro_yearly', 'kinwii_pro_monthly'];

/// Where Pro is offered. Each is a placement on the Superwall dashboard, where
/// a campaign decides which paywall it shows.
enum ProPlacement {
  onboardingComplete('onboarding_complete'),
  goalLimit('goal_limit'),
  routineLimit('routine_limit'),
  planningLimit('planning_limit'),
  settingsUpgrade('settings_upgrade'),
  customPrompts('custom_prompts'),
  weeklyInsights('weekly_insights'),
  todayNote('today_note');

  const ProPlacement(this.name);
  final String name;
}

enum ProPlan { monthly, yearly }

/// The Pro subscription on this Apple Account. Nothing is kept on a server:
/// Superwall reports the status, and StoreKit is read directly for the plan,
/// trial and renewal date (and so a subscription counts even before Superwall
/// has loaded, or without it).
@immutable
class ProStatus {
  const ProStatus({
    this.storeActive = false,
    this.superwallActive = false,
    this.plan,
    this.isTrial = false,
    this.expires,
    this.willRenew = true,
    this.testingUnlock = false,
  });

  /// StoreKit has an active Pro transaction.
  final bool storeActive;

  /// Superwall says the `pro` entitlement is active.
  final bool superwallActive;
  final ProPlan? plan;
  final bool isTrial;
  final DateTime? expires;
  final bool willRenew;

  /// Debug builds only: every Pro feature, without buying.
  final bool testingUnlock;

  bool get active => storeActive || superwallActive;
  bool get isPro => active || testingUnlock || _forcePro;

  ProStatus copyWith({
    bool? storeActive,
    bool? superwallActive,
    ProPlan? plan,
    bool clearPlan = false,
    bool? isTrial,
    DateTime? expires,
    bool clearExpires = false,
    bool? willRenew,
    bool? testingUnlock,
  }) =>
      ProStatus(
        storeActive: storeActive ?? this.storeActive,
        superwallActive: superwallActive ?? this.superwallActive,
        plan: clearPlan ? null : (plan ?? this.plan),
        isTrial: isTrial ?? this.isTrial,
        expires: clearExpires ? null : (expires ?? this.expires),
        willRenew: willRenew ?? this.willRenew,
        testingUnlock: testingUnlock ?? this.testingUnlock,
      );
}

/// Whether Pro is unlocked, and the way to unlock it. Superwall shows the
/// paywalls and makes the purchase; when it can't show one (no key, no
/// network, no matching campaign), Apple's own subscription sheet is shown
/// instead, so a skipped paywall never grants Pro.
class ProAccess extends StateNotifier<ProStatus> {
  ProAccess(this._settings) : super(const ProStatus());

  final SettingsRepository _settings;
  static const _store = MethodChannel('kinwii/store');
  static const _debugKey = 'debug';

  /// False without an API key (local runs, tests), so nothing reaches Superwall.
  static bool usesSuperwall = false;
  StreamSubscription<SubscriptionStatus>? _statusWatch;

  /// Once, at launch.
  static void configure() {
    final key = Platform.isIOS ? _superwallIosKey : _superwallAndroidKey;
    if (!key.startsWith('pk_')) return;
    final options = SuperwallOptions()
      ..logging.level = kDebugMode ? sw.LogLevel.warn : sw.LogLevel.error
      // The paywall speaks more languages than the app: pass the phone's own.
      ..localeIdentifier = L10n.paywallLocale;
    Superwall.configure(key, options: options);
    usesSuperwall = true;
  }

  Future<void> init() async {
    if (testingTools) {
      final debug = await _settings.getJson(_debugKey);
      if (debug?['unlockPro'] == true && mounted) state = state.copyWith(testingUnlock: true);
    }
    if (usesSuperwall) {
      _statusWatch = Superwall.shared.subscriptionStatus.listen((status) {
        if (!mounted) return;
        state = state.copyWith(superwallActive: status is SubscriptionStatusActive);
      });
    }
    // Renewals, refunds and purchases made on another device.
    _store.setMethodCallHandler((call) async {
      if (call.method == 'entitlementsChanged') await refresh();
    });
    await refresh();
  }

  @override
  void dispose() {
    _statusWatch?.cancel();
    super.dispose();
  }

  /// Reads the current plan from StoreKit.
  Future<void> refresh() async {
    if (!Platform.isIOS) return;
    Map<Object?, Object?>? info;
    try {
      info = await _store.invokeMethod<Map<Object?, Object?>>('currentEntitlement');
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
    if (!mounted) return;
    if (info == null) {
      state = state.copyWith(storeActive: false, clearPlan: true, isTrial: false, clearExpires: true, willRenew: true);
      return;
    }
    final productId = info['productId'] as String? ?? '';
    final expiresMs = info['expiresMs'] as int?;
    state = state.copyWith(
      storeActive: true,
      plan: productId.contains('year') ? ProPlan.yearly : ProPlan.monthly,
      isTrial: info['isTrial'] as bool? ?? false,
      expires: expiresMs == null ? null : DateTime.fromMillisecondsSinceEpoch(expiresMs),
      clearExpires: expiresMs == null,
      willRenew: info['willRenew'] as bool? ?? true,
    );
  }

  /// The app's own facts that campaigns and the paywall can use (counts and
  /// flags only, never anything the user wrote).
  Future<void> describe(Map<String, Object> attributes) async {
    if (!usesSuperwall) return;
    await Superwall.shared.setUserAttributes(attributes);
  }

  /// Offers Pro at [placement]. Returns whether the user has Pro afterwards.
  /// With Pro already, returns true at once.
  Future<bool> unlock(ProPlacement placement) async {
    if (state.isPro) return true;
    Analytics.track('pro_offered', {'placement': placement.name});
    if (!usesSuperwall) return _showStore();

    final done = Completer<bool>();
    final handler = PaywallPresentationHandler()
      ..onSkip((_) async {
        // No campaign, holdout or no audience match: never a free pass.
        if (!done.isCompleted) done.complete(await _showStore());
      })
      ..onError((_) async {
        if (!done.isCompleted) done.complete(await _showStore());
      })
      ..onDismiss((_, result) async {
        await refresh();
        final purchased = result is PurchasedPaywallResult || result is RestoredPaywallResult;
        if (!done.isCompleted) done.complete(purchased || state.isPro);
      });
    await Superwall.shared.registerPlacement(placement.name, handler: handler);
    return done.future;
  }

  /// The Pro offer as onboarding ends, from the `onboarding_complete`
  /// placement. It's never in the way: already Pro, without Superwall, not
  /// set up on the dashboard, or on any error, it just carries on.
  Future<void> offerAfterOnboarding() async {
    if (!usesSuperwall || state.isPro) return;
    final done = Completer<void>();
    void carryOn() {
      if (!done.isCompleted) done.complete();
    }

    final handler = PaywallPresentationHandler()
      ..onSkip((_) => carryOn())
      ..onError((_) => carryOn())
      ..onDismiss((_, __) {
        refresh();
        carryOn();
      });
    await Superwall.shared.registerPlacement(ProPlacement.onboardingComplete.name, handler: handler);
    return done.future;
  }

  /// Apple's own subscription sheet (iOS 17+). Returns whether Pro is active after.
  Future<bool> _showStore() async {
    if (!Platform.isIOS) return false;
    try {
      final active = await _store.invokeMethod<bool>('presentStore', {'productIds': proProductIds});
      await refresh();
      return active == true || state.isPro;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Asks the App Store for this Apple Account's purchases. Says whether Pro came back.
  Future<bool> restore() async {
    if (usesSuperwall) {
      await Superwall.shared.restorePurchases();
    } else if (Platform.isIOS) {
      try {
        await _store.invokeMethod('sync');
      } on MissingPluginException {
        // No StoreKit bridge (tests).
      }
    }
    await refresh();
    return state.active;
  }

  /// Apple's offer-code sheet (iOS only).
  Future<void> redeemCode() async {
    if (!Platform.isIOS) return;
    await _store.invokeMethod('redeemCode');
    await refresh();
  }

  /// Test builds only ([testingTools]).
  Future<void> setTestingUnlock(bool on) async {
    if (!testingTools) return;
    state = state.copyWith(testingUnlock: on);
    await _settings.setJson(_debugKey, {'unlockPro': on});
  }
}

final proStatusProvider = StateNotifierProvider<ProAccess, ProStatus>((ref) {
  final access = ProAccess(ref.watch(settingsRepoProvider));
  unawaited(access.init());
  return access;
});

final isProProvider = Provider<bool>((ref) => ref.watch(proStatusProvider).isPro);
