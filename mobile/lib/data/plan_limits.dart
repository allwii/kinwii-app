import 'package:drift/drift.dart';

import 'database.dart';

/// What the free plan includes. Pro removes both limits (unlimited goals,
/// unlimited planning days).
class PlanLimits {
  PlanLimits(this._db);
  final AppDatabase _db;

  static const freeGoals = 1;

  /// Active routines on the free plan.
  static const freeRoutines = 1;

  /// Days the free plan can plan: a day counts once it has a task dated on it
  /// or a finished reflection. Days without planning don't use any up, so
  /// skipping a weekend costs nothing.
  static const freePlanningDays = 10;

  Selectable<QueryRow> get _plannedDaysQuery => _db.customSelect(
        'SELECT date FROM tasks WHERE date IS NOT NULL '
        'UNION SELECT date FROM days WHERE reflected_at IS NOT NULL',
        readsFrom: {_db.tasks, _db.days},
      );

  Future<Set<String>> plannedDays() async =>
      (await _plannedDaysQuery.get()).map((r) => r.read<String>('date')).toSet();

  Stream<int> watchPlannedDayCount() => _plannedDaysQuery.watch().map((rows) => rows.length);

  /// Whether a free user can plan [date]: already planned, or days left.
  Future<bool> canPlan(String date) async {
    final planned = await plannedDays();
    return planned.contains(date) || planned.length < freePlanningDays;
  }
}
