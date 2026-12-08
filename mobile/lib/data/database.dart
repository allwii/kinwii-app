import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

enum GoalStatus { active, completed, archived }

enum PriorityStatus { open, done, dropped }

enum TaskStatus { open, done, dropped }

/// Journal entry kinds. `note` is a free capture that isn't one of the others.
/// New kinds go at the end: entries store the name.
enum EntryKind { learning, mistake, improvement, note, decision }

/// Whether you stayed steady under pressure, from the evening reflection.
enum Steadiness { no, mostly, yes }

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

  /// Mood, 1 (low) to 5 (great).
  IntColumn get mood => integer().nullable()();
  TextColumn get steady => textEnum<Steadiness>().nullable()();

  /// What moved the mood (optional).
  TextColumn get moodNote => text().nullable()();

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

  /// Decisions only: thought through for the long term (true) or rushed (false).
  BoolColumn get longTerm => boolean().nullable()();

  /// Set when an improvement was turned into a task.
  IntColumn get taskId => integer()
      .nullable()
      .references(Tasks, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Something you do again and again (post a video, an hour of SEO), on set
/// weekdays. Unlike a task it never carries over: a missed day is just missed.
class Routines extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  IntColumn get goalId => integer()
      .nullable()
      .references(Goals, #id, onDelete: KeyAction.setNull)();

  /// Weekdays it's on, as bits: Monday = 1 << 0 … Sunday = 1 << 6.
  IntColumn get weekdays => integer().withDefault(const Constant(127))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// YYYY-MM-DD: days before this don't count against it.
  TextColumn get startDate => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// A routine done on a day.
class RoutineChecks extends Table {
  IntColumn get routineId =>
      integer().references(Routines, #id, onDelete: KeyAction.cascade)();

  /// YYYY-MM-DD
  TextColumn get date => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {routineId, date};
}

/// Key-value app settings. Values are JSON-encoded.
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
    tables: [Goals, Weeks, Priorities, Tasks, Days, Entries, Settings, Routines, RoutineChecks])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// In-memory database for tests.
  AppDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(routines);
            await m.createTable(routineChecks);
          }
          if (from < 3) {
            await m.addColumn(days, days.mood);
            await m.addColumn(days, days.steady);
            await m.addColumn(days, days.moodNote);
            await m.addColumn(entries, entries.longTerm);
          }
        },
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
