import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/utils/dates.dart';
import 'database.dart';

import '../l10n/l10n.dart';

/// Export / import all user data as a single JSON file.
class BackupService {
  BackupService(this._db);
  final AppDatabase _db;

  static const formatVersion = 1;

  /// Tables in foreign-key order (parents first).
  List<TableInfo> get _tables => [
        _db.goals,
        _db.weeks,
        _db.priorities,
        _db.tasks,
        _db.days,
        _db.entries,
        _db.settings,
        _db.routines,
        _db.routineChecks,
      ];

  Future<Map<String, dynamic>> exportJson() async {
    final data = <String, dynamic>{};
    for (final table in _tables) {
      final rows = await _db
          .customSelect('SELECT * FROM ${table.actualTableName}',
              readsFrom: {table})
          .get();
      data[table.actualTableName] = rows.map((r) => r.data).toList();
    }
    return {
      'app': 'kinwii',
      'version': formatVersion,
      'schemaVersion': _db.schemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'data': data,
    };
  }

  /// Writes the export to a temporary file and returns it (for sharing).
  Future<File> exportToFile() async {
    final json = await exportJson();
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, 'kinwii-backup-${Dates.todayKey()}.json'));
    await file.writeAsString(const JsonEncoder.withIndent(' ').convert(json));
    return file;
  }

  /// Replaces all data with the contents of a backup. Throws
  /// [FormatException] if the file isn't a Kinwii backup.
  Future<void> importJson(String raw) async {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic> ||
        decoded['app'] != 'kinwii' ||
        decoded['data'] is! Map<String, dynamic>) {
      throw FormatException(L10n.current.backupNotKinwii);
    }
    final data = decoded['data'] as Map<String, dynamic>;

    await _db.transaction(() async {
      await _db.customStatement('PRAGMA defer_foreign_keys = ON');
      for (final table in _tables.reversed) {
        await _db.customStatement('DELETE FROM ${table.actualTableName}');
      }
      for (final table in _tables) {
        final rows = (data[table.actualTableName] as List?) ?? const [];
        final columns = table.$columns.map((c) => c.name).toSet();
        for (final row in rows.cast<Map<String, dynamic>>()) {
          final keys = row.keys.where(columns.contains).toList();
          if (keys.isEmpty) continue;
          final placeholders = List.filled(keys.length, '?').join(', ');
          await _db.customInsert(
            'INSERT INTO ${table.actualTableName} (${keys.join(', ')}) '
            'VALUES ($placeholders)',
            variables: [for (final k in keys) _variable(row[k])],
            updates: {table},
          );
        }
      }
    });
  }

  Variable _variable(Object? v) => switch (v) {
        null => const Variable(null),
        int i => Variable.withInt(i),
        double d => Variable.withReal(d),
        bool b => Variable.withBool(b),
        String s => Variable.withString(s),
        _ => Variable.withString(v.toString()),
      };
}
