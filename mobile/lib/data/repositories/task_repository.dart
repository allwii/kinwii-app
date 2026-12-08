import 'package:drift/drift.dart';

import '../../core/utils/dates.dart';
import '../database.dart';

class TaskRepository {
  TaskRepository(this._db);
  final AppDatabase _db;

  static const maxFocusPerDay = 3;

  List<OrderingTerm Function($TasksTable)> get _order => [
        (t) => OrderingTerm.desc(t.isFocus),
        (t) => OrderingTerm(expression: t.sortOrder),
        (t) => OrderingTerm(expression: t.id),
      ];

  Stream<List<TaskItem>> watchDay(String date) => (_db.select(_db.tasks)
        ..where((t) => t.date.equals(date))
        ..orderBy(_order))
      .watch();

  Future<List<TaskItem>> day(String date) => (_db.select(_db.tasks)
        ..where((t) => t.date.equals(date))
        ..orderBy(_order))
      .get();

  Future<TaskItem?> byId(int id) =>
      (_db.select(_db.tasks)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// All tasks dated within the week starting [weekStart].
  Stream<List<TaskItem>> watchWeek(String weekStart) {
    final end = Dates.addDaysKey(weekStart, 6);
    return (_db.select(_db.tasks)
          ..where((t) =>
              t.date.isBiggerOrEqualValue(weekStart) &
              t.date.isSmallerOrEqualValue(end))
          ..orderBy(_order))
        .watch();
  }

  Future<List<TaskItem>> week(String weekStart) {
    final end = Dates.addDaysKey(weekStart, 6);
    return (_db.select(_db.tasks)
          ..where((t) =>
              t.date.isBiggerOrEqualValue(weekStart) &
              t.date.isSmallerOrEqualValue(end)))
        .get();
  }

  /// Unscheduled ("later") open tasks.
  Stream<List<TaskItem>> watchLater() => (_db.select(_db.tasks)
        ..where((t) => t.date.isNull() & t.status.equalsValue(TaskStatus.open))
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
      .watch();

  /// Open tasks left on days before [date]: they need a decision.
  Stream<List<TaskItem>> watchOverdue(String date) => (_db.select(_db.tasks)
        ..where((t) =>
            t.date.isSmallerThanValue(date) &
            t.status.equalsValue(TaskStatus.open))
        ..orderBy([(t) => OrderingTerm(expression: t.date)]))
      .watch();

  Future<int> add({
    required String title,
    String? date,
    int? priorityId,
    bool isFocus = false,
    String? notes,
  }) async {
    final siblings = date == null ? <TaskItem>[] : await day(date);
    return _db.into(_db.tasks).insert(TasksCompanion.insert(
          title: title.trim(),
          date: Value(date),
          priorityId: Value(priorityId),
          isFocus: Value(isFocus),
          notes: Value(_blankToNull(notes)),
          sortOrder: Value(siblings.length),
        ));
  }

  Future<void> edit(
    int id, {
    required String title,
    String? notes,
    int? priorityId,
    required bool isFocus,
  }) =>
      (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(
          title: Value(title.trim()),
          notes: Value(_blankToNull(notes)),
          priorityId: Value(priorityId),
          isFocus: Value(isFocus),
        ),
      );

  Future<void> setDone(TaskItem task, bool done) =>
      (_db.update(_db.tasks)..where((t) => t.id.equals(task.id))).write(
        TasksCompanion(
          status: Value(done ? TaskStatus.done : TaskStatus.open),
          completedAt: Value(done ? DateTime.now() : null),
          dropReason: const Value(null),
        ),
      );

  /// Move to another day (or to "later" when [date] is null). Moving an open
  /// task forward counts as carrying it.
  Future<void> moveTo(TaskItem task, String? date) {
    final isCarry = task.date != null &&
        (date == null || date.compareTo(task.date!) > 0);
    return (_db.update(_db.tasks)..where((t) => t.id.equals(task.id))).write(
      TasksCompanion(
        date: Value(date),
        status: const Value(TaskStatus.open),
        completedAt: const Value(null),
        carryCount: Value(task.carryCount + (isCarry ? 1 : 0)),
      ),
    );
  }

  Future<void> drop(TaskItem task, {String? reason}) =>
      (_db.update(_db.tasks)..where((t) => t.id.equals(task.id))).write(
        TasksCompanion(
          status: const Value(TaskStatus.dropped),
          dropReason: Value(_blankToNull(reason)),
          completedAt: const Value(null),
        ),
      );

  Future<void> setDropReason(int id, String? reason) =>
      (_db.update(_db.tasks)..where((t) => t.id.equals(id)))
          .write(TasksCompanion(dropReason: Value(_blankToNull(reason))));

  Future<void> delete(int id) =>
      (_db.delete(_db.tasks)..where((t) => t.id.equals(id))).go();

  /// Tasks carried the most times, among tasks in the given week.
  Future<List<TaskItem>> mostCarried(String weekStart, {int limit = 3}) async {
    final tasks = await week(weekStart);
    final carried = tasks.where((t) => t.carryCount >= 2).toList()
      ..sort((a, b) => b.carryCount.compareTo(a.carryCount));
    return carried.take(limit).toList();
  }
}

String? _blankToNull(String? s) {
  final t = s?.trim();
  return (t == null || t.isEmpty) ? null : t;
}
