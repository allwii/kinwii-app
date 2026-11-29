import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

enum GoalStatus { active, completed, archived }

enum PriorityStatus { open, done, dropped }

enum TaskStatus { open, done, dropped }

/// Journal entry kinds. `note` is a free capture that isn't one of the three.
enum EntryKind { learning, mistake, improvement, note }

enum EntrySource { typed, captured, aiSorted }

class Goals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get why => text().nullable()();
  TextColumn get successCriteria => text().nullable()();
  TextColumn get category => text().nullable()();

  /// YYYY-MM-DD
  TextColumn get targetDate => text()();
  TextColumn get status =>
      textEnum<GoalStatus>().withDefault(Constant(GoalStatus.active.name))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get completedAt => dateTime().nullable()();
}

class Weeks extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Monday, YYYY-MM-DD
  TextColumn get weekStart => text().unique()();
  TextColumn get intention => text().nullable()();
  TextColumn get reviewText => text().nullable()();
  TextColumn get aiSummary => text().nullable()();
  DateTimeColumn get reviewedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Priorities extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get weekId =>
      integer().references(Weeks, #id, onDelete: KeyAction.cascade)();
  IntColumn get goalId => integer()
      .nullable()
      .references(Goals, #id, onDelete: KeyAction.setNull)();
  TextColumn get title => text()();
  TextColumn get doneDefinition => text().nullable()();
  TextColumn get status => textEnum<PriorityStatus>()
      .withDefault(Constant(PriorityStatus.open.name))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DataClassName('TaskItem')
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// YYYY-MM-DD, or null for "later" (unscheduled).
  TextColumn get date => text().nullable()();
  TextColumn get title => text()();
  TextColumn get notes => text().nullable()();
  IntColumn get priorityId => integer()
      .nullable()
      .references(Priorities, #id, onDelete: KeyAction.setNull)();
  BoolColumn get isFocus => boolean().withDefault(const Constant(false))();
  TextColumn get status =>
      textEnum<TaskStatus>().withDefault(Constant(TaskStatus.open.name))();
  TextColumn get dropReason => text().nullable()();

  /// How many times this task has been carried to a later day.
  IntColumn get carryCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// One row per journal day (created lazily when something is written).
class Days extends Table {
  /// YYYY-MM-DD
  TextColumn get date => text()();
  TextColumn get intention => text().nullable()();
  TextColumn get freeWrite => text().nullable()();
  DateTimeColumn get reflectedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {date};
}

/// A learning, mistake, improvement or note, written on a given day.
class Entries extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// YYYY-MM-DD
  TextColumn get date => text()();
  TextColumn get kind => textEnum<EntryKind>()();
  TextColumn get body => text()();
  IntColumn get goalId => integer()
      .nullable()
      .references(Goals, #id, onDelete: KeyAction.setNull)();
  TextColumn get source =>
      textEnum<EntrySource>().withDefault(Constant(EntrySource.typed.name))();

  /// Set when an improvement was turned into a task.
  IntColumn get taskId => integer()
      .nullable()
      .references(Tasks, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Key-value app settings. Values are JSON-encoded.
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
    tables: [Goals, Weeks, Priorities, Tasks, Days, Entries, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// In-memory database for tests.
  AppDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  static const fileName = 'kinwii.sqlite';

  /// The database lives in Application Support, which iOS includes in
  /// iCloud device backups and Android includes in Auto Backup.
  static Future<File> databaseFile() async {
    final dir = await getApplicationSupportDirectory();
    return File(p.join(dir.path, fileName));
  }
}

QueryExecutor _openConnection() {
  return LazyDatabase(() async {
    final file = await AppDatabase.databaseFile();
    return NativeDatabase.createInBackground(file);
  });
}
