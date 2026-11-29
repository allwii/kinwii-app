import 'package:drift/drift.dart';

import '../database.dart';

class WeekRepository {
  WeekRepository(this._db);
  final AppDatabase _db;

  /// Max priorities in one week, across all goals.
  static const maxPriorities = 5;

  Stream<Week?> watchWeek(String weekStart) => (_db.select(_db.weeks)
        ..where((w) => w.weekStart.equals(weekStart)))
      .watchSingleOrNull();

  Future<Week?> getWeek(String weekStart) => (_db.select(_db.weeks)
        ..where((w) => w.weekStart.equals(weekStart)))
      .getSingleOrNull();

  Future<Week> getOrCreateWeek(String weekStart) async {
    final existing = await getWeek(weekStart);
    if (existing != null) return existing;
    await _db.into(_db.weeks).insert(
          WeeksCompanion.insert(weekStart: weekStart),
          mode: InsertMode.insertOrIgnore,
        );
    return (await getWeek(weekStart))!;
  }

  Future<void> setIntention(String weekStart, String? intention) async {
    final week = await getOrCreateWeek(weekStart);
    await (_db.update(_db.weeks)..where((w) => w.id.equals(week.id))).write(
      WeeksCompanion(intention: Value(_blankToNull(intention))),
    );
  }

  Future<void> saveReview(
    String weekStart, {
    String? reviewText,
    String? aiSummary,
    bool complete = false,
  }) async {
    final week = await getOrCreateWeek(weekStart);
    await (_db.update(_db.weeks)..where((w) => w.id.equals(week.id))).write(
      WeeksCompanion(
        // null leaves the text unchanged; '' clears it.
        reviewText: reviewText == null
            ? const Value.absent()
            : Value(_blankToNull(reviewText)),
        aiSummary: aiSummary == null ? const Value.absent() : Value(aiSummary),
        reviewedAt: complete ? Value(DateTime.now()) : const Value.absent(),
      ),
    );
  }

  /// Weeks that have a written review, newest first.
  Stream<List<Week>> watchReviewedWeeks() => (_db.select(_db.weeks)
        ..where((w) => w.reviewedAt.isNotNull())
        ..orderBy([(w) => OrderingTerm.desc(w.weekStart)]))
      .watch();

  // --- Priorities ---

  Stream<List<PriorityWithGoal>> watchPriorities(String weekStart) {
    final query = _db.select(_db.priorities).join([
      innerJoin(_db.weeks, _db.weeks.id.equalsExp(_db.priorities.weekId)),
      leftOuterJoin(_db.goals, _db.goals.id.equalsExp(_db.priorities.goalId)),
    ])
      ..where(_db.weeks.weekStart.equals(weekStart))
      ..orderBy([
        OrderingTerm(expression: _db.priorities.sortOrder),
        OrderingTerm(expression: _db.priorities.id),
      ]);
    return query.watch().map((rows) => rows
        .map((r) => PriorityWithGoal(
              priority: r.readTable(_db.priorities),
              goal: r.readTableOrNull(_db.goals),
            ))
        .toList());
  }

  Future<List<Priority>> priorities(String weekStart) async {
    final week = await getWeek(weekStart);
    if (week == null) return [];
    return (_db.select(_db.priorities)
          ..where((p) => p.weekId.equals(week.id))
          ..orderBy([(p) => OrderingTerm(expression: p.sortOrder)]))
        .get();
  }

  Future<int> addPriority(
    String weekStart, {
    required String title,
    int? goalId,
    String? doneDefinition,
  }) async {
    final week = await getOrCreateWeek(weekStart);
    final existing = await priorities(weekStart);
    return _db.into(_db.priorities).insert(PrioritiesCompanion.insert(
          weekId: week.id,
          title: title.trim(),
          goalId: Value(goalId),
          doneDefinition: Value(_blankToNull(doneDefinition)),
          sortOrder: Value(existing.length),
        ));
  }

  Future<void> updatePriority(
    int id, {
    required String title,
    int? goalId,
    String? doneDefinition,
  }) =>
      (_db.update(_db.priorities)..where((p) => p.id.equals(id))).write(
        PrioritiesCompanion(
          title: Value(title.trim()),
          goalId: Value(goalId),
          doneDefinition: Value(_blankToNull(doneDefinition)),
        ),
      );

  Future<void> setPriorityStatus(int id, PriorityStatus status) =>
      (_db.update(_db.priorities)..where((p) => p.id.equals(id)))
          .write(PrioritiesCompanion(status: Value(status)));

  Future<void> deletePriority(int id) =>
      (_db.delete(_db.priorities)..where((p) => p.id.equals(id))).go();
}

class PriorityWithGoal {
  PriorityWithGoal({required this.priority, this.goal});
  final Priority priority;
  final Goal? goal;
}

String? _blankToNull(String? s) {
  final t = s?.trim();
  return (t == null || t.isEmpty) ? null : t;
}
