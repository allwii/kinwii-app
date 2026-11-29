import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../data/providers.dart';
import '../data/repositories/settings_repository.dart';

// RevenueCat API keys — pass via --dart-define (see dart_defines.json).
const _rcIosKey = String.fromEnvironment('REVENUECAT_IOS_KEY');
const _rcAndroidKey = String.fromEnvironment('REVENUECAT_ANDROID_KEY');

/// Local testing: --dart-define=KINWII_PRO=true treats the user as Pro.
const _forcePro = bool.fromEnvironment('KINWII_PRO');

enum ProPlan { monthly, yearly }

/// The Pro subscription on this store account, as the store reports it.
/// Nothing is kept on a server: the app asks the store (through RevenueCat's
/// SDK, with its anonymous user id) every launch and on every change.
@immutable
class ProStatus {
  const ProStatus({
    this.active = false,
    this.plan,
    this.isTrial = false,
    this.expires,
    this.willRenew = true,
    this.testingUnlock = false,
  });

  final bool active;
  final ProPlan? plan;
  final bool isTrial;
  final DateTime? expires;
  final bool willRenew;

  /// Debug builds only: every Pro feature, without buying.
  final bool testingUnlock;

  bool get isPro => active || testingUnlock || _forcePro;

  ProStatus copyWith({bool? testingUnlock}) => ProStatus(
        active: active,
        plan: plan,
        isTrial: isTrial,
        expires: expires,
        willRenew: willRenew,
        testingUnlock: testingUnlock ?? this.testingUnlock,
      );

  static ProStatus fromCustomerInfo(CustomerInfo info, {bool testingUnlock = false}) {
    final entitlement = info.entitlements.active.values.firstOrNull;
    if (entitlement == null) return ProStatus(testingUnlock: testingUnlock);
    return ProStatus(
      active: true,
      plan: entitlement.productIdentifier.contains('year') ? ProPlan.yearly : ProPlan.monthly,
      isTrial: entitlement.periodType == PeriodType.trial,
      expires: entitlement.expirationDate == null
          ? null
          : DateTime.tryParse(entitlement.expirationDate!)?.toLocal(),
      willRenew: entitlement.willRenew,
      testingUnlock: testingUnlock,
    );
  }
}

/// Whether Pro is unlocked, and the ways to unlock it.
class ProAccess extends StateNotifier<ProStatus> {
  ProAccess(this._settings) : super(const ProStatus());

  final SettingsRepository _settings;
  static const _debugKey = 'debug';

  static Future<void> configure() async {
    final key = Platform.isIOS ? _rcIosKey : _rcAndroidKey;
    if (key.isEmpty) return;
    try {
      await Purchases.setLogLevel(kDebugMode ? LogLevel.info : LogLevel.warn);
      await Purchases.configure(PurchasesConfiguration(key));
    } catch (e) {
      debugPrint('RevenueCat configure failed: $e');
    }
  }

  Future<void> init() async {
    if (kDebugMode) {
      final debug = await _settings.getJson(_debugKey);
      if (debug?['unlockPro'] == true && mounted) state = state.copyWith(testingUnlock: true);
    }
    if (!await Purchases.isConfigured) return;
    Purchases.addCustomerInfoUpdateListener(_apply);
    await refresh();
  }

  Future<void> refresh() async {
    if (!await Purchases.isConfigured) return;
    try {
      _apply(await Purchases.getCustomerInfo());
    } catch (_) {}
  }

  void _apply(CustomerInfo info) {
    if (!mounted) return;
    state = ProStatus.fromCustomerInfo(info, testingUnlock: state.testingUnlock);
  }

  /// Debug builds only.
  Future<void> setTestingUnlock(bool on) async {
    if (!kDebugMode) return;
    state = state.copyWith(testingUnlock: on);
    await _settings.setJson(_debugKey, {'unlockPro': on});
  }

  /// Returns true if the purchase left the user with Pro.
  Future<bool> purchase(Package package) async {
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      _apply(result.customerInfo);
      return state.isPro;
    } on PlatformException catch (e) {
      if (PurchasesErrorHelper.getErrorCode(e) == PurchasesErrorCode.purchaseCancelledError) {
        return false;
      }
      rethrow;
    }
  }

  Future<bool> restore() async {
    _apply(await Purchases.restorePurchases());
    return state.active;
  }

  /// Apple's offer-code sheet (iOS only).
  Future<void> redeemCode() async {
    if (!Platform.isIOS || !await Purchases.isConfigured) return;
    await Purchases.presentCodeRedemptionSheet();
  }

  static Future<Offering?> currentOffering() async {
    if (!await Purchases.isConfigured) return null;
    try {
      return (await Purchases.getOfferings()).current;
    } catch (_) {
      return null;
    }
  }
}

final proStatusProvider = StateNotifierProvider<ProAccess, ProStatus>((ref) {
  final access = ProAccess(ref.watch(settingsRepoProvider));
  unawaited(access.init());
  return access;
});

final isProProvider = Provider<bool>((ref) => ref.watch(proStatusProvider).isPro);
