import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';

import '../core/utils/dates.dart';
import 'database.dart';
import 'repositories/goal_repository.dart';
import 'repositories/journal_repository.dart';
import 'repositories/routine_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/task_repository.dart';
import 'repositories/week_repository.dart';

/// Debug only: run with --dart-define=KINWII_DEMO=true to fill an empty
/// database with a realistic week of data and skip onboarding.
const _demo = bool.fromEnvironment('KINWII_DEMO');

Future<void> seedDemoDataIfRequested(AppDatabase db) async {
  if (!kDebugMode || !_demo) return;
  final goals = GoalRepository(db);
  if (await goals.countActive() > 0) return;

  final weeks = WeekRepository(db);
  final tasks = TaskRepository(db);
  final journal = JournalRepository(db);
  final today = Dates.todayKey();
  final weekStart = Dates.weekStartKey(Dates.today());
  final lastWeek = Dates.addDaysKey(weekStart, -7);
  String day(int offset) => Dates.addDaysKey(today, offset);

  final goalId = await goals.create(
    title: 'Get my first 10 paying customers',
    why: 'I want to prove this business can stand on its own.',
    successCriteria: '10 customers paying monthly, without discounts',
    category: 'business',
    targetDate: Dates.key(Dates.addDays(Dates.today(), 70)),
  );

  // Last week, reviewed.
  final lp = await weeks.addPriority(lastWeek, title: 'Interview 5 potential customers', goalId: goalId);
  await weeks.setPriorityStatus(lp, PriorityStatus.done);
  await weeks.addPriority(lastWeek, title: 'Draft pricing page', goalId: goalId);
  await weeks.setIntention(lastWeek, 'Learn what people will actually pay for');
  await weeks.saveReview(lastWeek,
      reviewText: 'Interviews were the best use of time. I hid behind building the pricing page '
          'instead of asking people directly. Next week: ship it and ask.',
      complete: true);

  // This week.
  await weeks.setIntention(weekStart, 'Get the landing page live and start real sales conversations');
  final p1 = await weeks.addPriority(weekStart,
      title: 'Ship the landing page', goalId: goalId, doneDefinition: 'Live with pricing and a signup form');
  final p2 = await weeks.addPriority(weekStart, title: 'Have 10 sales calls', goalId: goalId);

  Future<void> task(String title, String date, int? p,
      {bool focus = false, bool done = false, int carried = 0}) async {
    final id = await tasks.add(title: title, date: date, priorityId: p, isFocus: focus);
    final t = (await tasks.day(date)).firstWhere((t) => t.id == id);
    if (done) await tasks.setDone(t, true);
    if (carried > 0) {
      await (db.update(db.tasks)..where((x) => x.id.equals(id)))
          .write(TasksCompanion(carryCount: Value(carried)));
    }
  }

  for (var i = -3; i < 0; i++) {
    if (day(i).compareTo(weekStart) < 0) continue;
    await task('Write landing page copy (${Dates.dayLabel(day(i))})', day(i), p1, focus: true, done: true);
    await task('2 sales calls', day(i), p2, focus: true, done: true);
    await task('Reply to accountant', day(i), null, done: true);
  }
  await task('Finish pricing section', today, p1, focus: true, carried: 2);
  await task('3 sales calls', today, p2, focus: true);
  await task('Record a 2-minute demo video', today, p1, focus: true, done: true);
  await task('Renew domain', today, null);

  // Journal.
  Future<void> entry(String date, EntryKind kind, String body) =>
      journal.addEntry(date: date, kind: kind, body: body, goalId: goalId);
  // A different evening each day, like a real week of reflections.
  const evenings = [
    (
      'Talk to customers before I touch the code',
      'People don\'t buy features. They buy back an afternoon a week.',
      'Spent the morning on email before doing the calls.',
      'Do sales calls before opening email.',
    ),
    (
      'Ship something small today',
      'Two of three people asked about price first. Put it above the fold.',
      'Rewrote the headline four times instead of testing one.',
      'Test two headlines with real visitors instead of guessing.',
    ),
    (
      'Ask every lead for a next step',
      'Following up the same day doubled my replies.',
      'Ended a good call without asking for a commitment.',
      'Close every call with one clear next step.',
    ),
  ];
  for (var i = -3; i < 0; i++) {
    final d = day(i);
    final e = evenings[i + 3];
    await journal.setIntention(d, e.$1);
    await entry(d, EntryKind.learning, e.$2);
    await entry(d, EntryKind.mistake, e.$3);
    await entry(d, EntryKind.improvement, e.$4);
    await journal.markReflected(d);
  }
  await journal.setFreeWrite(day(-1),
      'Good call with a bakery owner today. She said she\'d pay if it saved her the Sunday '
      'admin. I realized I\'ve been pitching the wrong thing. I wasted an hour polishing the '
      'logo. Next time I will ship the ugly version first.');
  await journal.setIntention(today, 'Finish the page before I open email');
  await entry(today, EntryKind.learning, 'A short demo video answers most questions before the call.');

  await SettingsRepository(db).update((s) => s.copyWith(onboardingComplete: true));

  // Routines, started last week, done on most days so far.
  final routines = RoutineRepository(db);
  Future<void> routine(String title, int weekdays, List<int> doneOffsets) async {
    final id = await routines.add(title: title, goalId: goalId, weekdays: weekdays);
    await (db.update(db.routines)..where((r) => r.id.equals(id)))
        .write(RoutinesCompanion(startDate: Value(lastWeek)));
    for (final o in doneOffsets) {
      await routines.setDone(id, day(o), true);
    }
  }

  await routine('Post a promo video', Weekdays.everyDay, [-3, -2, -1, 0]);
  await routine('1 hour of SEO', Weekdays.workdays, [-3, -1]);

  // Mood and decisions on the days already reflected.
  for (final (o, mood, steady, note) in [
    (-3, 4, Steadiness.yes, null),
    (-2, 2, Steadiness.no, 'Rushed three calls back to back, no break'),
    (-1, 4, Steadiness.mostly, null),
  ]) {
    await journal.setMood(day(o), mood);
    await journal.setSteady(day(o), steady);
    await journal.setMoodNote(day(o), note);
  }
  await journal.addEntry(
      date: day(-1),
      kind: EntryKind.decision,
      body: 'Build a referral loop before paying for more ads.',
      goalId: goalId,
      longTerm: true);
  await journal.addEntry(
      date: day(-2),
      kind: EntryKind.decision,
      body: 'Gave a 50% discount on the spot to close a deal.',
      goalId: goalId,
      longTerm: false);
}
