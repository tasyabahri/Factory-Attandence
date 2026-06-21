/// Global application constants for Factory Attendance.
///
/// All magic strings, numeric values, and configuration keys
/// should be centralized here to avoid scattering them across the codebase.
class AppConstants {
  AppConstants._();

  // ── App Info ──────────────────────────────────────────────────────────────
  static const String appName = 'Factory Attendance';
  static const String appVersion = '1.0.0';

  // ── Attendance ────────────────────────────────────────────────────────────
  /// Default work-start time (07:00 WIB)
  static const int workStartHour = 7;
  static const int workStartMinute = 0;

  /// Default work-end time (16:00 WIB)
  static const int workEndHour = 16;
  static const int workEndMinute = 0;

  /// Grace period in minutes before a check-in is marked "late"
  static const int latePeriodMinutes = 15;

  // ── Shared Preferences Keys ───────────────────────────────────────────────
  static const String keyEmployeeId = 'employee_id';
  static const String keyAuthToken = 'auth_token';
  static const String keyRememberMe = 'remember_me';

  // ── Misc ──────────────────────────────────────────────────────────────────
  /// Timeout duration for network requests
  static const Duration networkTimeout = Duration(seconds: 30);

  /// Maximum photo size allowed for face-check photos (bytes)
  static const int maxPhotoSizeBytes = 5 * 1024 * 1024; // 5 MB
}
