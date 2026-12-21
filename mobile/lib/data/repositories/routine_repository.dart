import 'package:intl/intl.dart';
import 'package:drift/drift.dart';

import '../../core/utils/dates.dart';
import '../database.dart';
import '../../l10n/l10n.dart';

/// Weekday bits for [Routine.weekdays]: Monday = 1 << 0 … Sunday = 1 << 6.
class Weekdays {
  Weekdays._();

  static const everyDay = 0x7F;
  static const workdays = 0x1F; // Mon–Fri

  static int bit(int weekday) => 1 << (weekday - DateTime.monday);

  static bool includes(int mask, String dateKey) => mask & bit(Dates.parse(dateKey).weekday) != 0;

  /// "Every day", "Weekdays", or "Mon, Wed, Fri".
  static String label(int mask) {
    final l = L10n.current;
    if (mask & everyDay == everyDay) return l.routineEveryDay;
    if (mask == workdays) return l.routineWeekdays;
    if (mask == 0x60) return l.routineWeekends;
    // Locale's short day names; intl lists them Sunday first.
    final names = DateFormat.E().dateSymbols.STANDALONESHORTWEEKDAYS;
    return [
      for (var i = 0; i < 7; i++)
        if (mask & (1 << i) != 0) names[(i + 1) % 7],
    ].join(l.listSeparator);
  }
}

/// How a routine went over a stretch of days.
class RoutineTally {
  const RoutineTally({required this.done, required this.due, required this.doneDays});

  /// Days it was done (scheduled or not).
  final int done;

  /// Scheduled days so far.
  final int due;
  final Set<String> doneDays;
}

class RoutineRepository {
  RoutineRepository(this._db);
  final AppDatabase _db;

  List<OrderingTerm Function($RoutinesTable)> get _order => [
        (r) => OrderingTerm(expression: r.sortOrder),
        (r) => OrderingTerm(expression: r.id),
      ];

  /// Active routines, in order.
  Stream<List<Routine>> watchActive() =>
      (_db.select(_db.routines)..where((r) => r.active.equals(true))..orderBy(_order)).watch();

  Future<int> countActive() async {
    final count = _db.routines.id.count();
    final q = _db.selectOnly(_db.routines)
      ..addColumns([count])
      ..where(_db.routines.active.equals(true));
    return (await q.getSingle()).read(count) ?? 0;
  }

  /// Every routine (paused too), for the weekly review.
  Stream<List<Routine>> watchAll() => (_db.select(_db.routines)..orderBy(_order)).watch();

  Future<int> add({required String title, int? goalId, int weekdays = Weekdays.everyDay}) async {
    final existing = await (_db.select(_db.routines)).get();
    return _db.into(_db.routines).insert(RoutinesCompanion.insert(
          title: title.trim(),
          goalId: Value(goalId),
          weekdays: Value(weekdays),
          startDate: Dates.todayKey(),
          sortOrder: Value(existing.length),
        ));
  }

  Future<void> edit(int id, {required String title, int? goalId, required int weekdays}) =>
      (_db.update(_db.routines)..where((r) => r.id.equals(id))).write(RoutinesCompanion(
        title: Value(title.trim()),
        goalId: Value(goalId),
        weekdays: Value(weekdays),
      ));

  /// Paused routines leave Today but keep their history.
  Future<void> setActive(int id, bool active) =>
      (_db.update(_db.routines)..where((r) => r.id.equals(id)))
          .write(RoutinesCompanion(active: Value(active)));

  Future<void> delete(int id) => (_db.delete(_db.routines)..where((r) => r.id.equals(id))).go();

  // --- Checks ---

  /// Routine ids done on [date].
  Stream<Set<int>> watchDoneOn(String date) =>
      (_db.select(_db.routineChecks)..where((c) => c.date.equals(date)))
          .watch()
          .map((rows) => rows.map((c) => c.routineId).toSet());

  Future<void> setDone(int routineId, String date, bool done) async {
    if (done) {
      await _db.into(_db.routineChecks).insert(
            RoutineChecksCompanion.insert(routineId: routineId, date: date),
            mode: InsertMode.insertOrIgnore,
          );
    } else {
      await (_db.delete(_db.routineChecks)
            ..where((c) => c.routineId.equals(routineId) & c.date.equals(date)))
          .go();
    }
  }

  /// Checks between [from] and [to] (inclusive), by routine id.
  Stream<Map<int, Set<String>>> watchChecks(String from, String to) =>
      (_db.select(_db.routineChecks)
            ..where((c) => c.date.isBiggerOrEqualValue(from) & c.date.isSmallerOrEqualValue(to)))
          .watch()
          .map((rows) {
        final out = <int, Set<String>>{};
        for (final c in rows) {
          out.putIfAbsent(c.routineId, () => {}).add(c.date);
        }
        return out;
      });

  /// [routine]'s tally over [days]: scheduled days from its start that are
  /// over, plus [today] once it's done (the day isn't missed until it ends).
  static RoutineTally tally(Routine routine, List<String> days, Set<String> doneDays, String today) {
    final done = doneDays.where(days.contains).toSet();
    final due = days
        .where((d) =>
            d.compareTo(routine.startDate) >= 0 &&
            Weekdays.includes(routine.weekdays, d) &&
            (d.compareTo(today) < 0 || (d == today && done.contains(d))))
        .length;
    return RoutineTally(done: done.length, due: due, doneDays: done);
  }
}
