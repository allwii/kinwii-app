import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

// RevenueCat API keys — pass via --dart-define.
const _rcIosKey = String.fromEnvironment('REVENUECAT_IOS_KEY');
const _rcAndroidKey = String.fromEnvironment('REVENUECAT_ANDROID_KEY');

/// Local testing: --dart-define=KINWII_PRO=true treats the user as Pro.
const _forcePro = bool.fromEnvironment('KINWII_PRO');

/// Pro status, read on the device from RevenueCat entitlements.
/// No server, no account: RevenueCat's anonymous app user ID is enough.
class SubscriptionNotifier extends StateNotifier<bool> {
  SubscriptionNotifier() : super(_forcePro);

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
    if (_forcePro || !await Purchases.isConfigured) return;
    Purchases.addCustomerInfoUpdateListener(_apply);
    await refresh();
  }

  Future<void> refresh() async {
    if (_forcePro || !await Purchases.isConfigured) return;
    try {
      _apply(await Purchases.getCustomerInfo());
    } catch (_) {}
  }

  void _apply(CustomerInfo info) {
    if (!mounted) return;
    state = _forcePro || info.entitlements.active.isNotEmpty;
  }

  /// Returns true if the purchase left the user with Pro.
  Future<bool> purchase(Package package) async {
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      _apply(result.customerInfo);
      return state;
    } on PlatformException catch (e) {
      if (PurchasesErrorHelper.getErrorCode(e) ==
          PurchasesErrorCode.purchaseCancelledError) {
        return false;
      }
      rethrow;
    }
  }

  Future<bool> restore() async {
    _apply(await Purchases.restorePurchases());
    return state;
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

final isProProvider = StateNotifierProvider<SubscriptionNotifier, bool>((ref) {
  final notifier = SubscriptionNotifier();
  unawaited(notifier.init());
  return notifier;
});
