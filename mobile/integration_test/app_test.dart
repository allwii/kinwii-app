// End-to-end test: drives the real app on a device/simulator from a fresh
// install through the whole loop.
//
// Run (fresh install first, so onboarding shows):
//   xcrun simctl uninstall <device> com.allvii.kinwii
//   flutter test integration_test/app_test.dart -d <device> \
//     --dart-define-from-file=dart_defines.json
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kinwii/core/utils/dates.dart';
import 'package:kinwii/data/database.dart';
import 'package:kinwii/data/plan_limits.dart';
import 'package:kinwii/data/providers.dart';
import 'package:kinwii/data/repositories/settings_repository.dart';
import 'package:kinwii/features/settings/settings_screen.dart';
import 'package:kinwii/features/tasks/task_widgets.dart';
import 'package:kinwii/main.dart' as app;
import 'package:kinwii/services/subscription_service.dart';
import 'package:superwallkit_flutter/superwallkit_flutter.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('full loop: onboarding → today → reflect → weekly review → journal',
      (tester) async {
    final report = <String, String>{};

    await app.main();
    await tester.pump();

    // ---------- Onboarding ----------
    await waitFor(tester, find.text('Get started'));
    await tapOn(tester, find.text('Get started'));
    // Pain: pick two struggles; the mirror screen answers them.
    await tapOn(tester, find.text('Busy, but not getting anywhere'));
    await tapOn(tester, find.text('I keep repeating the same mistakes'));
    await tapOn(tester, find.text('Continue'));
    await waitFor(tester, find.text('You\'re not lazy. You\'re missing a loop.'));
    await tapOn(tester, find.text('Build my plan'));
    await tapOn(tester, find.text('Build a business'));
    await tapOn(tester, find.text('Get my first 10 paying customers'));
    await tapOn(tester, find.text('Continue'));
    await tapOn(tester, find.text('Skip')); // why
    await tapOn(tester, find.text('Continue')); // reflection style (prompts)

    // First week: wait for the drafted priorities.
    await waitFor(tester, find.text('Your first week'));
    await waitUntilGone(tester, find.byType(CircularProgressIndicator));
    final container = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    report['on-device AI available'] =
        '${await container.read(aiServiceProvider).isAvailable()}';
    await tapOn(tester, find.text('Commit to this week'));
    // Climax: the plan assembles from the goal down to tonight.
    await waitFor(tester, find.text('Your plan is ready'));
    await waitFor(tester, find.text('Get my first 10 paying customers'));
    await settle(tester, 2000); // let the reveal finish
    await tapOn(tester, find.text('Continue'));
    // Benefits: one per struggle picked.
    await waitFor(tester, find.text('What changes for you'));
    expect(find.text('Three focus tasks a day'), findsOneWidget);
    expect(find.text('Mistakes become improvements'), findsOneWidget);
    expect(find.text('A journal you can use'), findsNothing);
    await tapOn(tester, find.text('Continue'));

    // Reminders: skip (the OS permission dialog can't be driven from Flutter).
    await waitFor(tester, find.text('When should we nudge you?'), timeout: 10);
    await tapOn(tester, find.text('Not now'));

    // Paywall: Superwall's onboarding_complete placement. It's a web view the
    // test can't tap, so it checks it's showing and closes it through the SDK.
    report['Superwall configured'] = '${ProAccess.usesSuperwall}';
    final onboardingPaywall = await waitForPaywall(tester);
    report['onboarding paywall'] = onboardingPaywall ? 'shown' : 'not shown';
    if (onboardingPaywall) await Superwall.shared.dismiss();
    report['Pro (entitlement)'] = '${container.read(isProProvider)}';

    // ---------- Today ----------
    await waitFor(tester, find.text('Focus'));
    final today = Dates.todayKey();
    final weekStart = Dates.weekStartKey(Dates.today());
    final tasks = container.read(taskRepoProvider);
    final journal = container.read(journalRepoProvider);
    final weeks = container.read(weekRepoProvider);
    final goals = container.read(goalRepoProvider);
    final settingsRepo = container.read(settingsRepoProvider);

    expect((await settingsRepo.load()).onboardingComplete, isTrue);
    final goalList = await goals.activeGoals();
    expect(goalList.single.title, 'Get my first 10 paying customers');
    final priorities = await weeks.priorities(weekStart);
    expect(priorities, isNotEmpty);
    var todayTasks = await tasks.day(today);
    expect(todayTasks.single.isFocus, isTrue, reason: 'first focus task from onboarding');
    expect(todayTasks.single.priorityId, priorities.first.id);
    expect(find.text(todayTasks.single.title), findsWidgets);

    // Add an "other" task.
    await tapOn(tester, find.text('Add task'));
    await tester.enterText(find.widgetWithText(TextField, 'What needs doing?'), 'Renew domain');
    await tapOn(tester, find.widgetWithText(ElevatedButton, 'Add'));
    await waitFor(tester, find.text('Renew domain'));

    // Complete the focus task by tapping its checkbox.
    final focusTitle = todayTasks.single.title;
    await tapOn(tester, checkboxFor(focusTitle));
    await settle(tester);
    todayTasks = await tasks.day(today);
    expect(todayTasks.firstWhere((t) => t.title == focusTitle).status, TaskStatus.done);

    // Capture a learning during the day.
    await tapOn(tester, find.widgetWithText(ActionChip, 'Learning'));
    await tester.enterText(
        find.widgetWithText(TextField, 'What did you learn or realise?'), 'Zebra customers buy on Fridays');
    await tapOn(tester, find.widgetWithText(ElevatedButton, 'Save'));
    await waitFor(tester, find.text('Zebra customers buy on Fridays'));

    // ---------- Evening reflection ----------
    await scrollTo(tester, find.text('Reflect on today'));
    await tapOn(tester, find.text('Reflect on today'));
    await waitFor(tester, find.text('Close the day'));
    // Carry the open task to tomorrow.
    await tapOn(tester, find.text('Tomorrow'));
    await waitFor(tester, find.text('Everything is closed out. Nice.'));
    await tapOn(tester, find.text('Next'));

    // Write: prompts mode.
    await waitFor(tester, find.text(defaultPrompts[0]));
    await tester.enterText(find.widgetWithText(TextField, 'Write as much as you like…'),
        'Short demos answer most questions before the call.');
    await tester.enterText(find.widgetWithText(TextField, 'Be honest, not harsh…'),
        'I checked email before doing the sales calls.');
    await tester.enterText(find.widgetWithText(TextField, 'Next time, I will…'),
        'Next time I will do sales calls before opening email.');
    dismissKeyboard();
    await tapOn(tester, find.text('Next'));

    // Tomorrow: turn the improvement into a task.
    await waitFor(tester, find.text('Your improvements'.toUpperCase()));
    await tapOn(tester, find.widgetWithText(TextButton, 'Make task'));
    await waitFor(tester, find.byType(AlertDialog));
    await tapOn(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text('Add task')));
    await waitUntilGone(tester, find.byType(AlertDialog));
    await tapOn(tester, find.text('Finish reflection'));
    await waitFor(tester, find.text('Saved. Tomorrow is ready.'));

    final entries = await journal.entriesForDay(today);
    expect(entries.map((e) => e.kind).toSet(),
        {EntryKind.learning, EntryKind.mistake, EntryKind.improvement});
    expect(entries, hasLength(4)); // captured learning + 3 written
    expect((await journal.day(today))!.reflectedAt, isNotNull);
    final tomorrowTasks = await tasks.day(Dates.addDaysKey(today, 1));
    final carried = tomorrowTasks.firstWhere((t) => t.title == 'Renew domain');
    expect(carried.carryCount, 1);
    final improvement = entries.firstWhere((e) => e.kind == EntryKind.improvement);
    expect(improvement.taskId, isNotNull);
    final fromImprovement = tomorrowTasks.firstWhere((t) => t.id == improvement.taskId);
    report['improvement → task'] = '"${fromImprovement.title}" (focus: ${fromImprovement.isFocus})';

    // ---------- Weekly review & plan ----------
    await tapOn(tester, find.byIcon(Icons.view_week_outlined));
    await waitFor(tester, find.text(priorities.first.title));
    final banner = find.text('Weekly review & plan · 15 min');
    await tapOn(tester, banner.evaluate().isNotEmpty ? banner : find.text('Review this week'));
    await waitFor(tester, find.text('How did the week go?'));
    await tapOn(tester, find.text('Next: Your entries'));
    await waitFor(tester, find.text('What the week taught you'));
    expect(find.textContaining('Zebra customers'), findsOneWidget);
    await tapOn(tester, find.text('Next: Write'));
    await tester.enterText(find.widgetWithText(TextField, 'This week…'),
        'Calls moved the needle. Email in the morning did not.');
    dismissKeyboard();
    await tapOn(tester, find.text('Next: Plan next week'));
    await tapOn(tester, find.textContaining('Priority for'));
    await tester.enterText(find.widgetWithText(TextField, 'e.g. Ship the landing page'), 'Close 3 customers');
    await tapOn(tester, find.widgetWithText(ElevatedButton, 'Save'));
    await waitFor(tester, find.text('Close 3 customers'));
    await tapOn(tester, find.text('Finish review'));
    await waitFor(tester, find.text('Week reviewed. Next week is planned.'));

    final week = await weeks.getWeek(weekStart);
    expect(week!.reviewedAt, isNotNull);
    expect(week.reviewText, 'Calls moved the needle. Email in the morning did not.');
    final nextWeek = await weeks.priorities(Dates.addDaysKey(weekStart, 7));
    expect(nextWeek.map((p) => p.title), contains('Close 3 customers'));

    // ---------- Journal search ----------
    await tapOn(tester, find.byIcon(Icons.menu_book_outlined));
    await waitFor(tester, find.text('Search everything you\'ve written'));
    await tester.enterText(find.byType(TextField).first, 'zebra');
    await settle(tester);
    expect(find.textContaining('Zebra customers'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'nothing-matches-this');
    await settle(tester);
    expect(find.text('Nothing matches.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '');
    dismissKeyboard();
    await tapOn(tester, find.widgetWithText(InkWell, 'Mistake').first);
    await settle(tester);
    expect(find.textContaining('checked email'), findsOneWidget);
    expect(find.textContaining('Zebra customers'), findsNothing);

    // ---------- Goals ----------
    await tapOn(tester, find.byIcon(Icons.flag_outlined));
    await tapOn(tester, find.text('Get my first 10 paying customers'));
    await waitFor(tester, find.text('LESSONS · 4'));
    await tester.pageBack();
    await settle(tester);

    // ---------- Settings ----------
    await tapOn(tester, find.byIcon(Icons.wb_sunny_outlined));
    await tapOn(tester, find.byIcon(Icons.settings_outlined));
    await waitFor(tester, find.text('Settings'));
    expect(find.text('Turn every goal into real progress'), findsOneWidget); // Pro upsell card
    await scrollTo(tester, find.text('Reflection style'),
        scrollable: find.descendant(of: find.byType(SettingsScreen), matching: find.byType(Scrollable)).first);
    await tapOn(tester, find.text('Reflection style'));
    await tapOn(tester, find.text('Write freely'));
    await settle(tester);
    expect((await settingsRepo.load()).reflectionMode, ReflectionMode.freeWrite);
    await tester.pageBack();
    await settle(tester);

    // ---------- Free plan: an 11th planning day opens the paywall ----------
    final limits = container.read(planLimitsProvider);
    for (var i = 60; (await limits.plannedDays()).length < PlanLimits.freePlanningDays; i++) {
      await tasks.add(title: 'filler $i', date: Dates.addDaysKey(today, i)); // far ahead
    }
    await settle(tester);
    await tapOn(tester, find.byIcon(Icons.view_week_outlined));
    await tapOn(tester, find.byIcon(Icons.chevron_right).first); // next week
    await settle(tester);
    final newDay = Dates.addDaysKey(weekStart, 7 + 6); // next Sunday: not planned
    expect(await container.read(planLimitsProvider).canPlan(newDay), isFalse);
    await tapOn(tester, find.text(Dates.parse(newDay).day.toString()).last);
    await scrollTo(tester, find.text('Add task'));
    await tapOn(tester, find.text('Add task'));
    await tester.enterText(find.widgetWithText(TextField, 'What needs doing?'), 'Over the limit');
    await tapOn(tester, find.widgetWithText(ElevatedButton, 'Add'));
    final limitPaywall = await waitForPaywall(tester);
    report['planning-day limit'] =
        limitPaywall ? 'paywall shown on day ${PlanLimits.freePlanningDays + 1}' : 'no paywall shown';
    expect(limitPaywall, isTrue);
    await Superwall.shared.dismiss();
    await settle(tester, 1500);
    expect((await tasks.day(newDay)).where((t) => t.title == 'Over the limit'), isEmpty);
    Navigator.of(tester.element(find.text('New task'))).pop(); // close the task sheet
    await settle(tester);

    // ---------- Reminders scheduling ----------
    await settingsRepo.update((s) => s.copyWith(remindersConfigured: true));
    await container.read(notificationServiceProvider).apply(await settingsRepo.load());
    final plugin = FlutterLocalNotificationsPlugin();
    final perms = await plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.checkPermissions();
    final pending = await plugin.pendingNotificationRequests();
    if (perms == null || perms.isEnabled) {
      expect(pending.map((p) => p.id).toSet(), {100, 200, 300});
      report['reminders scheduled'] = pending.map((p) => '${p.title} (${p.payload})').join('; ');
    } else {
      // iOS drops scheduled notifications for apps without permission, and the
      // permission prompt is a system dialog the test can't tap.
      report['reminders scheduled'] =
          'skipped: notifications not permitted on this simulator (${pending.length} pending)';
    }

    // ---------- Backup round-trip on the real database ----------
    final backup = container.read(backupServiceProvider);
    final before = jsonEncode((await backup.exportJson())['data']);
    await backup.importJson(jsonEncode(await backup.exportJson()));
    final after = jsonEncode((await backup.exportJson())['data']);
    expect(after, before);
    report['backup round-trip'] = 'identical (${before.length} bytes)';

    // Print a summary for the run log.
    // ignore: avoid_print
    print('E2E REPORT\n${report.entries.map((e) => '  ${e.key}: ${e.value}').join('\n')}');
  }, timeout: const Timeout(Duration(minutes: 5)));
}

// ---------- helpers ----------

Future<void> settle(WidgetTester t, [int ms = 600]) async {
  for (var i = 0; i < ms ~/ 50; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

Future<void> waitFor(WidgetTester t, Finder f, {int timeout = 20}) async {
  final end = DateTime.now().add(Duration(seconds: timeout));
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 100));
    if (f.evaluate().isNotEmpty) return;
  }
  throw TestFailure('Timed out waiting for $f');
}

Future<void> waitUntilGone(WidgetTester t, Finder f, {int timeout = 30}) async {
  final end = DateTime.now().add(Duration(seconds: timeout));
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 100));
    if (f.evaluate().isEmpty) return;
  }
  throw TestFailure('Still showing after ${timeout}s: $f');
}

Future<void> tapOn(WidgetTester t, Finder f) async {
  await waitFor(t, f);
  await t.ensureVisible(f.first);
  await t.pump(const Duration(milliseconds: 100));
  await t.tap(f.first);
  await settle(t, 400);
}

void dismissKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

/// The checkbox of the task tile showing [title].
Finder checkboxFor(String title) {
  final tile = find.ancestor(of: find.text(title), matching: find.byType(TaskTile)).first;
  return find.descendant(of: tile, matching: find.byType(AnimatedContainer)).first;
}

Future<void> scrollTo(WidgetTester t, Finder f, {Finder? scrollable}) async {
  if (f.evaluate().isNotEmpty) return;
  // From the top, so it's found whether it's above or below (Today moves
  // the reflect card to the top in the evening).
  final list = scrollable ?? find.byType(Scrollable).first;
  await t.fling(list, const Offset(0, 4000), 4000);
  await settle(t, 600);
  if (f.evaluate().isNotEmpty) return;
  await t.scrollUntilVisible(f, 300, scrollable: list);
  await settle(t, 300);
}

/// Whether a Superwall paywall is on screen (it's native, outside Flutter's
/// tree, so this asks the SDK).
Future<bool> waitForPaywall(WidgetTester t, {int timeout = 25}) async {
  final end = DateTime.now().add(Duration(seconds: timeout));
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 250));
    if (await Superwall.shared.getIsPaywallPresented()) return true;
  }
  return false;
}
