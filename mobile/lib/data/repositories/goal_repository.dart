import 'package:drift/drift.dart';

import '../database.dart';
import '../plan_limits.dart';

class GoalRepository {
  GoalRepository(this._db);
  final AppDatabase _db;

  /// Free users get 1 active goal, Pro users up to 3.
  static const maxActiveFree = PlanLimits.freeGoals;
  static const maxActivePro = 3;

  Stream<List<Goal>> watchActive() => (_db.select(_db.goals)
        ..where((g) => g.status.equalsValue(GoalStatus.active))
        ..orderBy([(g) => OrderingTerm(expression: g.sortOrder), (g) => OrderingTerm(expression: g.id)]))
      .watch();

  Stream<List<Goal>> watchInactive() => (_db.select(_db.goals)
        ..where((g) => g.status.equalsValue(GoalStatus.active).not())
        ..orderBy([(g) => OrderingTerm.desc(g.createdAt)]))
      .watch();

  Stream<Goal?> watchGoal(int id) =>
      (_db.select(_db.goals)..where((g) => g.id.equals(id))).watchSingleOrNull();

  Future<List<Goal>> activeGoals() => (_db.select(_db.goals)
        ..where((g) => g.status.equalsValue(GoalStatus.active))
        ..orderBy([(g) => OrderingTerm(expression: g.sortOrder)]))
      .get();

  Future<int> countActive() async => (await activeGoals()).length;

  Future<int> create({
    required String title,
    String? why,
    String? successCriteria,
    String? category,
    required String targetDate,
  }) async {
    final count = await countActive();
    return _db.into(_db.goals).insert(GoalsCompanion.insert(
          title: title.trim(),
          why: Value(_blankToNull(why)),
          successCriteria: Value(_blankToNull(successCriteria)),
          category: Value(category),
          targetDate: targetDate,
          sortOrder: Value(count),
        ));
  }

  Future<void> updateGoal(
    int id, {
    required String title,
    String? why,
    String? successCriteria,
    required String targetDate,
  }) =>
      (_db.update(_db.goals)..where((g) => g.id.equals(id))).write(
        GoalsCompanion(
          title: Value(title.trim()),
          why: Value(_blankToNull(why)),
          successCriteria: Value(_blankToNull(successCriteria)),
          targetDate: Value(targetDate),
        ),
      );

  Future<void> setStatus(int id, GoalStatus status) =>
      (_db.update(_db.goals)..where((g) => g.id.equals(id))).write(
        GoalsCompanion(
          status: Value(status),
          completedAt: Value(
              status == GoalStatus.completed ? DateTime.now() : null),
        ),
      );

  Future<void> delete(int id) =>
      (_db.delete(_db.goals)..where((g) => g.id.equals(id))).go();

  /// All weekly priorities ever set for this goal, newest week first.
  Stream<List<GoalWeekPriority>> watchPriorityHistory(int goalId) {
    final query = _db.select(_db.priorities).join([
      innerJoin(_db.weeks, _db.weeks.id.equalsExp(_db.priorities.weekId)),
    ])
      ..where(_db.priorities.goalId.equals(goalId))
      ..orderBy([
        OrderingTerm.desc(_db.weeks.weekStart),
        OrderingTerm(expression: _db.priorities.sortOrder),
      ]);
    return query.watch().map((rows) => rows
        .map((r) => GoalWeekPriority(
              week: r.readTable(_db.weeks),
              priority: r.readTable(_db.priorities),
            ))
        .toList());
  }

  /// Focus-task completion for a goal: (done, total) over focus tasks whose
  /// priority belongs to this goal, excluding future days.
  Stream<({int done, int total})> watchFocusStats(int goalId, String todayKey) {
    final query = _db.select(_db.tasks).join([
      innerJoin(
          _db.priorities, _db.priorities.id.equalsExp(_db.tasks.priorityId)),
    ])
      ..where(_db.priorities.goalId.equals(goalId) &
          _db.tasks.isFocus.equals(true) &
          _db.tasks.date.isSmallerOrEqualValue(todayKey) &
          _db.tasks.status.equalsValue(TaskStatus.dropped).not());
    return query.watch().map((rows) {
      final tasks = rows.map((r) => r.readTable(_db.tasks)).toList();
      return (
        done: tasks.where((t) => t.status == TaskStatus.done).length,
        total: tasks.length,
      );
    });
  }
}

class GoalWeekPriority {
  GoalWeekPriority({required this.week, required this.priority});
  final Week week;
  final Priority priority;
}

String? _blankToNull(String? s) {
  final t = s?.trim();
  return (t == null || t.isEmpty) ? null : t;
}
