import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kinwii/l10n/l10n.dart';
import 'package:kinwii/main.dart' as app;

import 'app_test.dart' show waitFor, tapOn, settle;

/// Opens each screen for App Store screenshots (see marketing/appstore).
/// Run on a fresh iPhone 6.9" simulator with KINWII_DEMO=true and
/// KINWII_PRO=true (and KINWII_DEMO_DATE=2026-12-03, a Thursday, for a
/// lived-in week); capture with `xcrun simctl io <device> screenshot` at
/// each "SHOT <name>" line into marketing/appstore/raw/.
/// Add --dart-define=KINWII_LOCALE=<code> (e.g. de, ar, zh_Hant) to capture
/// the same screens in another language.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('store screens', (tester) async {
    Future<void> hold(String name) async {
      await settle(tester, 2500);
      debugPrint('SHOT $name');
      await tester.pump(const Duration(seconds: 4));
    }

    GoRouter router() => GoRouter.of(tester.element(find.byType(Scaffold).first));
    Future<void> open(String route, String name) async {
      router().go(route);
      await hold(name);
    }

    await app.main();
    final l = L10n.current;
    await waitFor(tester, find.text(l.shellTabToday), timeout: 30);
    await hold('today');
    await open('/week', 'week');
    await open('/goals', 'goals');
    await open('/goals/1', 'goal');
    await open('/journal', 'journal');
    await open('/week/review', 'review');
    await open('/today', 'today2');
    router().push('/reflect');
    await hold('reflect1');
    await tapOn(tester, find.text(l.reflectNext));
    final fields = find.byType(TextField);
    await waitFor(tester, fields);
    const texts = [
      'Customers reply faster to a 2-minute video than to a long email.',
      'Spent an hour polishing the logo instead of shipping.',
      'Ship the rough version first, then make it better.',
    ];
    for (var i = 0; i < texts.length && i < fields.evaluate().length; i++) {
      await tester.enterText(fields.at(i), texts[i]);
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await hold('reflect2');
    await tapOn(tester, find.text(l.reflectNext));
    await hold('reflect3');
  });
}
