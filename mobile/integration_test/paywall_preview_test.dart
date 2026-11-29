// Preview: opens the live Superwall paywall and holds it on screen, so it can
// be captured (xcrun simctl io <device> screenshot). Run with
// --dart-define=KINWII_DEMO=true --dart-define-from-file=dart_defines.json
// and, optionally, --dart-define=PLACEMENT=goal_limit.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kinwii/main.dart' as app;
import 'package:kinwii/services/subscription_service.dart';
import 'package:superwallkit_flutter/superwallkit_flutter.dart';

const _placement = String.fromEnvironment('PLACEMENT', defaultValue: 'settings_upgrade');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('show paywall', (tester) async {
    await app.main();
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final container = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    final placement = ProPlacement.values.firstWhere((p) => p.name == _placement);
    container.read(proStatusProvider.notifier).unlock(placement);
    var shown = false;
    for (var i = 0; i < 100 && !shown; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      shown = await Superwall.shared.getIsPaywallPresented();
    }
    expect(shown, isTrue);
    // ignore: avoid_print
    print('PAYWALL_SHOWN');
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    await Superwall.shared.dismiss();
  }, timeout: const Timeout(Duration(minutes: 3)));
}
