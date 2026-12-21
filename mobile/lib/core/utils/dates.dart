import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

/// Date helpers. Days and weeks are stored as ISO `YYYY-MM-DD` strings so
/// they compare and sort correctly and never shift with time zones.
/// Weeks start on Monday.
class Dates {
  Dates._();

  // Always Latin digits: keys are stored and compared, never shown.
  static final _keyFormat = DateFormat('yyyy-MM-dd', 'en_US');

  /// Debug only (store screenshots): --dart-define=KINWII_DEMO_DATE=2026-12-03
  /// pins "today", so the demo week looks the same on any day.
  static const _demoDate = String.fromEnvironment('KINWII_DEMO_DATE');

  static DateTime today() =>
      kDebugMode && _demoDate.isNotEmpty ? DateTime.parse(_demoDate) : dateOnly(DateTime.now());

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static String key(DateTime d) => _keyFormat.format(d);

  static String todayKey() => key(today());

  static DateTime parse(String key) => DateTime.parse(key);

  static DateTime addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  static String addDaysKey(String key, int days) =>
      Dates.key(addDays(parse(key), days));

  static DateTime weekStart(DateTime d) =>
      dateOnly(d).subtract(Duration(days: d.weekday - DateTime.monday));

  static String weekStartKey(DateTime d) => key(weekStart(d));

  /// The 7 day keys of the week starting at [weekStartKey].
  static List<String> daysOfWeek(String weekStartKey) =>
      List.generate(7, (i) => addDaysKey(weekStartKey, i));

  static bool isToday(String key) => key == todayKey();

  /// "Thu, Nov 28"
  static String dayLabel(String key) =>
      DateFormat.MMMEd().format(parse(key));

  /// "Thursday, November 28"
  static String longDayLabel(String key) =>
      DateFormat.MMMMEEEEd().format(parse(key));

  /// "Nov 24 – 30" or "Nov 28 – Dec 4"
  static String weekLabel(String weekStartKey) {
    final start = parse(weekStartKey);
    final end = addDays(start, 6);
    final startLabel = DateFormat.MMMd().format(start);
    final endLabel = start.month == end.month
        ? DateFormat.d().format(end)
        : DateFormat.MMMd().format(end);
    return '$startLabel – $endLabel';
  }

  /// "Mar 2, 2027"
  static String shortDate(String key) =>
      DateFormat.yMMMd().format(parse(key));

  /// Whole weeks between today and [key] (negative if past).
  static int weeksUntil(String key) =>
      (parse(key).difference(today()).inDays / 7).ceil();
}
