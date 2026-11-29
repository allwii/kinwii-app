import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinwii/core/utils/dates.dart';
import 'package:kinwii/data/backup_service.dart';
import 'package:kinwii/data/database.dart';
import 'package:kinwii/data/plan_limits.dart';
import 'package:kinwii/data/repositories/goal_repository.dart';
import 'package:kinwii/data/repositories/journal_repository.dart';
import 'package:kinwii/data/repositories/settings_repository.dart';
import 'package:kinwii/data/repositories/task_repository.dart';
import 'package:kinwii/data/repositories/week_repository.dart';
import 'package:kinwii/services/ai_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late TaskRepository tasks;
  late JournalRepository journal;
  late WeekRepository weeks;
  late GoalRepository goals;

  setUp(() {
    db = AppDatabase.memory();
    tasks = TaskRepository(db);
    journal = JournalRepository(db);
    weeks = WeekRepository(db);
    goals = GoalRepository(db);
  });

  tearDown(() => db.close());

  group('Dates', () {
    test('week starts on Monday', () {
      expect(Dates.weekStartKey(DateTime(2026, 11, 28)), '2026-11-23'); // Saturday
      expect(Dates.weekStartKey(DateTime(2026, 11, 23)), '2026-11-23'); // Monday
      expect(Dates.weekStartKey(DateTime(2026, 11, 29)), '2026-11-23'); // Sunday
    });

    test('adding days crosses months', () {
      expect(Dates.addDaysKey('2026-11-30', 1), '2026-12-01');
      expect(Dates.daysOfWeek('2026-11-30').last, '2026-12-06');
    });
  });

  group('Tasks', () {
    test('moving forward counts as a carry, moving back does not', () async {
      final id = await tasks.add(title: 'Write pricing copy', date: '2026-11-23', isFocus: true);
      var t = (await tasks.day('2026-11-23')).single;
      expect(t.id, id);

      await tasks.moveTo(t, '2026-11-24');
      t = (await tasks.day('2026-11-24')).single;
      expect(t.carryCount, 1);

      await tasks.moveTo(t, '2026-11-25');
      t = (await tasks.day('2026-11-25')).single;
      expect(t.carryCount, 2);

      await tasks.moveTo(t, '2026-11-24');
      t = (await tasks.day('2026-11-24')).single;
      expect(t.carryCount, 2);
    });

    test('overdue lists open tasks from earlier days only', () async {
      await tasks.add(title: 'old open', date: '2026-11-20');
      final doneId = await tasks.add(title: 'old done', date: '2026-11-20');
      await tasks.add(title: 'today', date: '2026-11-23');
      final done = (await tasks.day('2026-11-20')).firstWhere((t) => t.id == doneId);
      await tasks.setDone(done, true);

      final overdue = await tasks.watchOverdue('2026-11-23').first;
      expect(overdue.map((t) => t.title), ['old open']);
    });

    test('drop keeps the reason; completing clears it', () async {
      await tasks.add(title: 'call', date: '2026-11-23');
      var t = (await tasks.day('2026-11-23')).single;
      await tasks.drop(t, reason: 'not needed');
      t = (await tasks.day('2026-11-23')).single;
      expect(t.status, TaskStatus.dropped);
      expect(t.dropReason, 'not needed');
      await tasks.setDone(t, true);
      t = (await tasks.day('2026-11-23')).single;
      expect(t.status, TaskStatus.done);
      expect(t.dropReason, isNull);
    });
  });

  group('Weeks & goals', () {
    test('priorities join their goal, focus stats count only past focus tasks', () async {
      final goalId = await goals.create(title: 'First 10 customers', targetDate: '2027-02-15');
      final pId = await weeks.addPriority('2026-11-23', title: 'Ship landing page', goalId: goalId);
      final list = await weeks.watchPriorities('2026-11-23').first;
      expect(list.single.goal!.title, 'First 10 customers');

      await tasks.add(title: 'a', date: '2026-11-23', priorityId: pId, isFocus: true);
      await tasks.add(title: 'b', date: '2026-11-24', priorityId: pId, isFocus: true);
      await tasks.add(title: 'future', date: '2026-11-30', priorityId: pId, isFocus: true);
      await tasks.add(title: 'not focus', date: '2026-11-23', priorityId: pId);
      final a = (await tasks.day('2026-11-23')).firstWhere((t) => t.title == 'a');
      await tasks.setDone(a, true);

      final stats = await goals.watchFocusStats(goalId, '2026-11-28').first;
      expect(stats, (done: 1, total: 2));
    });

    test('saveReview with null text keeps existing text', () async {
      await weeks.saveReview('2026-11-23', reviewText: 'Good week');
      await weeks.saveReview('2026-11-23', complete: true);
      final w = await weeks.getWeek('2026-11-23');
      expect(w!.reviewText, 'Good week');
      expect(w.reviewedAt, isNotNull);
    });
  });

  group('Journal', () {
    test('timeline filters by text and kind, newest first', () async {
      await journal.addEntry(date: '2026-11-23', kind: EntryKind.learning, body: 'Customers care about speed');
      await journal.addEntry(date: '2026-11-24', kind: EntryKind.mistake, body: 'Spent the morning on email');
      await journal.addEntry(date: '2026-11-24', kind: EntryKind.improvement, body: 'Email only after noon');
      await journal.setFreeWrite('2026-11-25', 'Long day talking to customers.');

      final all = await journal.watchTimeline().first;
      expect(all.map((d) => d.date), ['2026-11-25', '2026-11-24', '2026-11-23']);

      final email = await journal.watchTimeline(query: 'EMAIL').first;
      expect(email.single.date, '2026-11-24');
      expect(email.single.entries, hasLength(2));

      final mistakes = await journal.watchTimeline(kinds: {EntryKind.mistake}).first;
      expect(mistakes.single.entries.single.body, 'Spent the morning on email');

      // Free-write text is searchable too.
      final customers = await journal.watchTimeline(query: 'customers').first;
      expect(customers.map((d) => d.date), ['2026-11-25', '2026-11-23']);
    });

    test('timeline updates when a day is edited', () async {
      final stream = journal.watchTimeline();
      final seen = <int>[];
      final sub = stream.listen((days) => seen.add(days.length));
      await pumpEventQueue();
      await journal.setIntention('2026-11-23', 'Finish pricing');
      await pumpEventQueue();
      await sub.cancel();
      expect(seen.first, 0);
      expect(seen.last, 1);
    });

    test('reflected days for a week', () async {
      await journal.markReflected('2026-11-23');
      await journal.markReflected('2026-11-25');
      await journal.markReflected('2026-12-01');
      expect(await journal.watchReflectedDays('2026-11-23').first, {'2026-11-23', '2026-11-25'});
    });
  });

  group('Free plan limits', () {
    test('a day counts once it has a task or a finished reflection', () async {
      final limits = PlanLimits(db);
      expect(await limits.plannedDays(), isEmpty);
      await tasks.add(title: 'a', date: '2026-11-23');
      await tasks.add(title: 'b', date: '2026-11-23'); // same day counts once
      await tasks.add(title: 'later'); // no date: doesn't count
      await journal.setIntention('2026-11-24', 'x'); // intention alone doesn't count
      await journal.markReflected('2026-11-25');
      expect(await limits.plannedDays(), {'2026-11-23', '2026-11-25'});
    });

    test('free users can plan 10 days, and keep using days already planned', () async {
      final limits = PlanLimits(db);
      for (var i = 0; i < PlanLimits.freePlanningDays; i++) {
        await tasks.add(title: 't$i', date: Dates.addDaysKey('2026-11-01', i));
      }
      expect(await limits.canPlan('2026-11-01'), isTrue); // already planned
      expect(await limits.canPlan('2026-11-30'), isFalse); // an 11th day
    });
  });

  group('Settings', () {
    test('round-trips and defaults', () async {
      final repo = SettingsRepository(db);
      expect((await repo.load()).onboardingComplete, isFalse);
      await repo.update((s) => s.copyWith(
            onboardingComplete: true,
            reflectionMode: ReflectionMode.freeWrite,
            evening: s.evening.copyWith(time: const TimeOfDay(hour: 22, minute: 15)),
          ));
      final s = await repo.load();
      expect(s.onboardingComplete, isTrue);
      expect(s.reflectionMode, ReflectionMode.freeWrite);
      expect(s.evening.hour, 22);
      expect(s.evening.minute, 15);
      expect(s.prompts, defaultPrompts);
    });
  });

  group('Backup', () {
    test('export then import into a fresh database restores everything', () async {
      final goalId = await goals.create(title: 'Learn Spanish', why: 'Family', targetDate: '2027-03-01');
      final pId = await weeks.addPriority('2026-11-23', title: '4 lessons', goalId: goalId);
      final taskId = await tasks.add(title: 'Lesson 1', date: '2026-11-23', priorityId: pId, isFocus: true);
      final entryId = await journal.addEntry(
          date: '2026-11-23', kind: EntryKind.improvement, body: 'Practice before work', goalId: goalId);
      await journal.linkTask(entryId, taskId);
      await journal.markReflected('2026-11-23');
      await SettingsRepository(db).update((s) => s.copyWith(onboardingComplete: true));

      final json = jsonEncode(await BackupService(db).exportJson());

      final fresh = AppDatabase.memory();
      // Something already in the fresh DB gets replaced.
      await GoalRepository(fresh).create(title: 'to be replaced', targetDate: '2027-01-01');
      await BackupService(fresh).importJson(json);

      final restoredGoals = await GoalRepository(fresh).activeGoals();
      expect(restoredGoals.single.title, 'Learn Spanish');
      expect(restoredGoals.single.why, 'Family');
      final t = (await TaskRepository(fresh).day('2026-11-23')).single;
      expect(t.isFocus, isTrue);
      expect(t.priorityId, pId);
      final e = (await JournalRepository(fresh).entriesForDay('2026-11-23')).single;
      expect(e.kind, EntryKind.improvement);
      expect(e.taskId, taskId);
      expect((await JournalRepository(fresh).day('2026-11-23'))!.reflectedAt, isNotNull);
      expect((await SettingsRepository(fresh).load()).onboardingComplete, isTrue);
      await fresh.close();
    });

    test('rejects files that are not Kinwii backups', () async {
      expect(() => BackupService(db).importJson('{"hello": 1}'), throwsFormatException);
    });
  });

  group('AI fallback (no on-device model)', () {
    // No platform handler is registered in tests → MissingPluginException.
    final ai = AiService(channel: const MethodChannel('kinwii/ai-test'));

    test('reports unavailable', () async {
      expect(await ai.isAvailable(), isFalse);
    });

    test('drafts template priorities for the category', () async {
      final r = await ai.draftPriorities(goal: 'Run a 10K', category: 'fitness', count: 2);
      expect(r.usedAi, isFalse);
      expect(r.value, ['Complete 3 workouts', 'Sleep 7+ hours on 5 nights']);
    });

    test('sorts a free write with keywords', () async {
      final r = await ai.sortFreeWrite(
        'Spent two hours on calls. I realized customers want a free trial. '
        'I wasted the morning on email. Next time I will block mornings for deep work.',
      );
      expect(r.usedAi, isFalse);
      expect(r.value.map((i) => i.kind), [EntryKind.learning, EntryKind.mistake, EntryKind.improvement]);
    });

    test('turns an improvement into a short task', () async {
      final r = await ai.improvementToTask('Next time I will block mornings for deep work.');
      expect(r.value, 'Block mornings for deep work');
    });

    test('no weekly summary without AI', () async {
      final r = await ai.weeklySummary(
          entries: const [], focusDone: 2, focusPlanned: 3, priorities: const ['x'], mostCarried: const []);
      expect(r, isNull);
    });
  });
}
