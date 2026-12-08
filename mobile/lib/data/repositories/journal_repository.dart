import 'package:drift/drift.dart';

import '../../core/utils/dates.dart';
import '../database.dart';

/// Daily pages (intention, free write, reflected flag) and journal entries
/// (learnings, mistakes, improvements, notes).
class JournalRepository {
  JournalRepository(this._db);
  final AppDatabase _db;

  // --- Days ---

  Stream<Day?> watchDay(String date) =>
      (_db.select(_db.days)..where((d) => d.date.equals(date)))
          .watchSingleOrNull();

  Future<Day?> day(String date) =>
      (_db.select(_db.days)..where((d) => d.date.equals(date)))
          .getSingleOrNull();

  Future<void> _ensureDay(String date) => _db.into(_db.days).insert(
        DaysCompanion.insert(date: date),
        mode: InsertMode.insertOrIgnore,
      );

  Future<void> setIntention(String date, String? intention) async {
    await _ensureDay(date);
    await (_db.update(_db.days)..where((d) => d.date.equals(date)))
        .write(DaysCompanion(intention: Value(_blankToNull(intention))));
  }

  Future<void> setFreeWrite(String date, String? text) async {
    await _ensureDay(date);
    await (_db.update(_db.days)..where((d) => d.date.equals(date)))
        .write(DaysCompanion(freeWrite: Value(_blankToNull(text))));
  }

  Future<void> markReflected(String date) async {
    await _ensureDay(date);
    await (_db.update(_db.days)..where((d) => d.date.equals(date)))
        .write(DaysCompanion(reflectedAt: Value(DateTime.now())));
  }

  /// Mood, 1 (low) to 5 (great); null clears it.
  Future<void> setMood(String date, int? mood) async {
    await _ensureDay(date);
    await (_db.update(_db.days)..where((d) => d.date.equals(date)))
        .write(DaysCompanion(mood: Value(mood)));
  }

  Future<void> setSteady(String date, Steadiness? steady) async {
    await _ensureDay(date);
    await (_db.update(_db.days)..where((d) => d.date.equals(date)))
        .write(DaysCompanion(steady: Value(steady)));
  }

  Future<void> setMoodNote(String date, String? note) async {
    await _ensureDay(date);
    await (_db.update(_db.days)..where((d) => d.date.equals(date)))
        .write(DaysCompanion(moodNote: Value(_blankToNull(note))));
  }

  /// The week's day rows (only days that have one), in date order.
  Stream<List<Day>> watchDaysOfWeek(String weekStart) {
    final end = Dates.addDaysKey(weekStart, 6);
    return (_db.select(_db.days)
          ..where((d) => d.date.isBiggerOrEqualValue(weekStart) & d.date.isSmallerOrEqualValue(end))
          ..orderBy([(d) => OrderingTerm(expression: d.date)]))
        .watch();
  }

  /// Day keys within the week that have a completed reflection.
  Stream<Set<String>> watchReflectedDays(String weekStart) {
    final end = Dates.addDaysKey(weekStart, 6);
    return (_db.select(_db.days)
          ..where((d) =>
              d.date.isBiggerOrEqualValue(weekStart) &
              d.date.isSmallerOrEqualValue(end) &
              d.reflectedAt.isNotNull()))
        .watch()
        .map((rows) => rows.map((d) => d.date).toSet());
  }

  // --- Entries ---

  Stream<List<Entry>> watchEntriesForDay(String date) =>
      (_db.select(_db.entries)
            ..where((e) => e.date.equals(date))
            ..orderBy([(e) => OrderingTerm(expression: e.id)]))
          .watch();

  Future<List<Entry>> entriesForDay(String date) => (_db.select(_db.entries)
        ..where((e) => e.date.equals(date))
        ..orderBy([(e) => OrderingTerm(expression: e.id)]))
      .get();

  Stream<List<Entry>> watchEntriesForWeek(String weekStart) {
    final end = Dates.addDaysKey(weekStart, 6);
    return (_db.select(_db.entries)
          ..where((e) =>
              e.date.isBiggerOrEqualValue(weekStart) &
              e.date.isSmallerOrEqualValue(end))
          ..orderBy([
            (e) => OrderingTerm(expression: e.date),
            (e) => OrderingTerm(expression: e.id),
          ]))
        .watch();
  }

  Future<List<Entry>> entriesForWeek(String weekStart) =>
      watchEntriesForWeek(weekStart).first;

  Stream<List<Entry>> watchEntriesForGoal(int goalId) =>
      (_db.select(_db.entries)
            ..where((e) => e.goalId.equals(goalId))
            ..orderBy([(e) => OrderingTerm.desc(e.date)]))
          .watch();

  Future<int> addEntry({
    required String date,
    required EntryKind kind,
    required String body,
    int? goalId,
    EntrySource source = EntrySource.typed,
    bool? longTerm,
  }) async {
    await _ensureDay(date);
    return _db.into(_db.entries).insert(EntriesCompanion.insert(
          date: date,
          kind: kind,
          body: body.trim(),
          goalId: Value(goalId),
          source: Value(source),
          longTerm: Value(kind == EntryKind.decision ? longTerm : null),
        ));
  }

  Future<void> updateEntry(int id,
          {required String body, required EntryKind kind, int? goalId, bool? longTerm}) =>
      (_db.update(_db.entries)..where((e) => e.id.equals(id))).write(
        EntriesCompanion(
          body: Value(body.trim()),
          kind: Value(kind),
          goalId: Value(goalId),
          longTerm: Value(kind == EntryKind.decision ? longTerm : null),
        ),
      );

  Future<void> linkTask(int entryId, int taskId) =>
      (_db.update(_db.entries)..where((e) => e.id.equals(entryId)))
          .write(EntriesCompanion(taskId: Value(taskId)));

  Future<void> deleteEntry(int id) =>
      (_db.delete(_db.entries)..where((e) => e.id.equals(id))).go();

  // --- Journal timeline & search ---

  /// Journal timeline: every day that has writing or entries, newest first.
  /// Filters are optional; [query] matches entry text, intentions and free
  /// writes (case-insensitive).
  Stream<List<JournalDay>> watchTimeline({
    String query = '',
    Set<EntryKind> kinds = const {},
    int? goalId,
  }) {
    // A watch query over both tables re-emits whenever either changes.
    return _db
        .customSelect('SELECT 1', readsFrom: {_db.days, _db.entries})
        .watch()
        .asyncMap((_) => _timeline(query, kinds, goalId));
  }

  Future<List<JournalDay>> _timeline(
      String query, Set<EntryKind> kinds, int? goalId) async {
    final q = query.trim().toLowerCase();
    final allEntries = await (_db.select(_db.entries)
          ..orderBy([(e) => OrderingTerm(expression: e.id)]))
        .get();
    final days = {for (final d in await _db.select(_db.days).get()) d.date: d};
    final byDate = <String, List<Entry>>{};
    for (final e in allEntries) {
      byDate.putIfAbsent(e.date, () => []).add(e);
    }
    final dateKeys = {...days.keys, ...byDate.keys}.toList()
      ..sort((a, b) => b.compareTo(a));

    final filtering = q.isNotEmpty || kinds.isNotEmpty || goalId != null;
    final result = <JournalDay>[];
    for (final date in dateKeys) {
      final day = days[date];
      var entries = byDate[date] ?? const <Entry>[];
      final dayText =
          [day?.intention, day?.freeWrite].whereType<String>().join('\n');

      if (filtering) {
        entries = entries.where((e) {
          if (kinds.isNotEmpty && !kinds.contains(e.kind)) return false;
          if (goalId != null && e.goalId != goalId) return false;
          if (q.isNotEmpty && !e.body.toLowerCase().contains(q)) return false;
          return true;
        }).toList();
        final dayTextMatches = kinds.isEmpty &&
            goalId == null &&
            q.isNotEmpty &&
            dayText.toLowerCase().contains(q);
        if (entries.isEmpty && !dayTextMatches) continue;
      } else if (entries.isEmpty && dayText.isEmpty) {
        continue;
      }
      result.add(JournalDay(date: date, day: day, entries: entries));
    }
    return result;
  }
}

class JournalDay {
  JournalDay({required this.date, this.day, required this.entries});
  final String date;
  final Day? day;
  final List<Entry> entries;
}

String? _blankToNull(String? s) {
  final t = s?.trim();
  return (t == null || t.isEmpty) ? null : t;
}
