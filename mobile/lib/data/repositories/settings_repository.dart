import 'dart:convert';

import 'package:flutter/material.dart' show TimeOfDay;

import '../database.dart';

import '../../l10n/l10n.dart';

enum ReflectionMode { prompts, freeWrite }

class Reminder {
  const Reminder({required this.enabled, required this.hour, required this.minute});
  final bool enabled;
  final int hour;
  final int minute;

  TimeOfDay get time => TimeOfDay(hour: hour, minute: minute);

  Reminder copyWith({bool? enabled, TimeOfDay? time}) => Reminder(
        enabled: enabled ?? this.enabled,
        hour: time?.hour ?? hour,
        minute: time?.minute ?? minute,
      );

  Map<String, dynamic> toJson() =>
      {'enabled': enabled, 'hour': hour, 'minute': minute};

  factory Reminder.fromJson(Map<String, dynamic>? j, Reminder fallback) =>
      j == null
          ? fallback
          : Reminder(
              enabled: j['enabled'] as bool? ?? fallback.enabled,
              hour: j['hour'] as int? ?? fallback.hour,
              minute: j['minute'] as int? ?? fallback.minute,
            );
}

/// Default reflection prompts, in the user's language. Pro users can
/// customise them.
List<String> get defaultPrompts {
  final l = L10n.current;
  return [l.promptDefaultLearned, l.promptDefaultMistake, l.promptDefaultDifferently, l.promptDefaultDecided];
}

/// The defaults as stored. Settings are saved with the prompts, so a saved
/// English default is shown in the current language, and a default in any
/// language is saved as English.
const _storedDefaultPrompts = [
  'What did I learn today?',
  'What went wrong, or what mistake did I make?',
  'What will I do differently?',
  'What did I decide today? Did I think long term?',
];

class AppSettings {
  const AppSettings({
    this.onboardingComplete = false,
    this.reflectionMode = ReflectionMode.prompts,
    this.morning = const Reminder(enabled: true, hour: 8, minute: 0),
    this.evening = const Reminder(enabled: true, hour: 21, minute: 0),
    this.weekly = const Reminder(enabled: true, hour: 18, minute: 0),
    this.remindersConfigured = false,
    this.lockEnabled = false,
    this.analyticsEnabled = true,
    this.aiEnabled = true,
    List<String>? prompts,
  }) : _prompts = prompts;

  final bool onboardingComplete;
  final ReflectionMode reflectionMode;

  /// Morning planning reminder (daily).
  final Reminder morning;

  /// Evening reflection reminder (daily).
  final Reminder evening;

  /// Weekly review reminder (Sundays).
  final Reminder weekly;

  /// True once the user has been asked about reminders.
  final bool remindersConfigured;
  final bool lockEnabled;
  final bool analyticsEnabled;
  final bool aiEnabled;
  final List<String>? _prompts;
  List<String> get prompts => _prompts ?? defaultPrompts;

  AppSettings copyWith({
    bool? onboardingComplete,
    ReflectionMode? reflectionMode,
    Reminder? morning,
    Reminder? evening,
    Reminder? weekly,
    bool? remindersConfigured,
    bool? lockEnabled,
    bool? analyticsEnabled,
    bool? aiEnabled,
    List<String>? prompts,
  }) =>
      AppSettings(
        onboardingComplete: onboardingComplete ?? this.onboardingComplete,
        reflectionMode: reflectionMode ?? this.reflectionMode,
        morning: morning ?? this.morning,
        evening: evening ?? this.evening,
        weekly: weekly ?? this.weekly,
        remindersConfigured: remindersConfigured ?? this.remindersConfigured,
        lockEnabled: lockEnabled ?? this.lockEnabled,
        analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
        aiEnabled: aiEnabled ?? this.aiEnabled,
        prompts: prompts ?? _prompts,
      );

  Map<String, dynamic> toJson() => {
        'onboardingComplete': onboardingComplete,
        'reflectionMode': reflectionMode.name,
        'morning': morning.toJson(),
        'evening': evening.toJson(),
        'weekly': weekly.toJson(),
        'remindersConfigured': remindersConfigured,
        'lockEnabled': lockEnabled,
        'analyticsEnabled': analyticsEnabled,
        'aiEnabled': aiEnabled,
        'prompts': [
          for (var i = 0; i < prompts.length; i++)
            i < _storedDefaultPrompts.length && prompts[i] == defaultPrompts[i]
                ? _storedDefaultPrompts[i]
                : prompts[i],
        ],
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) {
    const d = AppSettings();
    // Prompts saved before a kind was added get its default.
    final saved = (j['prompts'] as List?)?.cast<String>();
    final defaults = defaultPrompts;
    final prompts = saved == null
        ? null
        : [
            for (var i = 0; i < defaults.length; i++)
              i >= saved.length || saved[i] == _storedDefaultPrompts[i] ? defaults[i] : saved[i],
          ];
    return AppSettings(
      onboardingComplete: j['onboardingComplete'] as bool? ?? false,
      reflectionMode: ReflectionMode.values.firstWhere(
        (m) => m.name == j['reflectionMode'],
        orElse: () => ReflectionMode.prompts,
      ),
      morning: Reminder.fromJson(j['morning'] as Map<String, dynamic>?, d.morning),
      evening: Reminder.fromJson(j['evening'] as Map<String, dynamic>?, d.evening),
      weekly: Reminder.fromJson(j['weekly'] as Map<String, dynamic>?, d.weekly),
      remindersConfigured: j['remindersConfigured'] as bool? ?? false,
      lockEnabled: j['lockEnabled'] as bool? ?? false,
      analyticsEnabled: j['analyticsEnabled'] as bool? ?? true,
      aiEnabled: j['aiEnabled'] as bool? ?? true,
      prompts: prompts,
    );
  }
}

class SettingsRepository {
  SettingsRepository(this._db);
  final AppDatabase _db;

  static const _appKey = 'app_settings';

  Future<Map<String, dynamic>?> getJson(String key) async {
    final row = await (_db.select(_db.settings)..where((s) => s.key.equals(key)))
        .getSingleOrNull();
    return row == null ? null : jsonDecode(row.value) as Map<String, dynamic>;
  }

  Future<void> setJson(String key, Map<String, dynamic> value) =>
      _db.into(_db.settings).insertOnConflictUpdate(
            SettingsCompanion.insert(key: key, value: jsonEncode(value)),
          );

  Future<AppSettings> load() async {
    final j = await getJson(_appKey);
    return j == null ? const AppSettings() : AppSettings.fromJson(j);
  }

  Stream<AppSettings> watch() =>
      (_db.select(_db.settings)..where((s) => s.key.equals(_appKey)))
          .watchSingleOrNull()
          .map((row) => row == null
              ? const AppSettings()
              : AppSettings.fromJson(
                  jsonDecode(row.value) as Map<String, dynamic>));

  Future<void> save(AppSettings settings) => setJson(_appKey, settings.toJson());

  Future<void> update(AppSettings Function(AppSettings) change) async =>
      save(change(await load()));
}
