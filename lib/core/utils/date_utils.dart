import 'package:intl/intl.dart';

/// Extension methods and helpers for [DateTime] objects.
///
/// These keep date-formatting logic out of the presentation layer and
/// ensure locale-aware, consistent formatting across the entire app.
extension AppDateTimeExtension on DateTime {
  // ── Formatting ─────────────────────────────────────────────────────────────

  /// `"Senin, 31 Mei 2026"`
  String get toFullIndonesianDate =>
      DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(this);

  /// `"31 Mei 2026"`
  String get toShortIndonesianDate =>
      DateFormat('dd MMMM yyyy', 'id_ID').format(this);

  /// `"07:45"` – HH:mm format (24-hour clock)
  String get toTimeString => DateFormat('HH:mm').format(this);

  /// `"07:45:22"` – full time with seconds
  String get toTimeWithSecondsString => DateFormat('HH:mm:ss').format(this);

  /// `"2026-05-31"` – ISO date segment, useful as Firestore document IDs
  String get toIsoDateString => DateFormat('yyyy-MM-dd').format(this);

  /// `"2026-05"` – year-month key for monthly grouping
  String get toYearMonthKey => DateFormat('yyyy-MM').format(this);

  // ── Comparisons ────────────────────────────────────────────────────────────

  /// Returns true if [this] is on the same calendar day as [other].
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// Returns true if [this] is today.
  bool get isToday => isSameDay(DateTime.now());

  // ── Derived helpers ────────────────────────────────────────────────────────

  /// Returns a new [DateTime] set to midnight (00:00:00) on [this] day.
  DateTime get startOfDay => DateTime(year, month, day);

  /// Returns a new [DateTime] set to 23:59:59.999 on [this] day.
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  /// Returns the first moment of the current month.
  DateTime get startOfMonth => DateTime(year, month, 1);

  /// Returns the last moment of the current month.
  DateTime get endOfMonth => DateTime(year, month + 1, 0, 23, 59, 59, 999);
}

/// Standalone date utilities that don't require an extension context.
abstract final class AppDateUtils {
  /// Parses an ISO-8601 string safely, returning null on failure.
  static DateTime? tryParse(String? iso) {
    if (iso == null || iso.isEmpty) return null;
    return DateTime.tryParse(iso);
  }

  /// Converts a Firestore [Timestamp]-like map `{ "_seconds": n }` to [DateTime].
  static DateTime? fromTimestampMap(Map<String, dynamic>? map) {
    if (map == null) return null;
    final seconds = map['_seconds'] as int?;
    if (seconds == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
  }

  /// Calculates working hours between [checkIn] and [checkOut] in minutes.
  static int workingMinutes(DateTime checkIn, DateTime checkOut) =>
      checkOut.difference(checkIn).inMinutes.abs();
}
