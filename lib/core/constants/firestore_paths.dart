/// Centralized Firestore collection and document path definitions.
///
/// Using constants prevents typos and makes refactoring paths trivial.
/// All paths mirror the Firestore database schema exactly.
class FirestorePaths {
  FirestorePaths._();

  // ── Collections ───────────────────────────────────────────────────────────
  static const String employees = 'employees';
  static const String attendances = 'attendances';
  static const String shifts = 'shifts';
  static const String departments = 'departments';

  // ── Sub-collections ───────────────────────────────────────────────────────
  /// `/employees/{employeeId}/monthly_summary/{yearMonth}`
  static const String monthlySummary = 'monthly_summary';

  // ── Document ID helpers ───────────────────────────────────────────────────

  /// Builds the path to a specific employee document.
  static String employeeDoc(String employeeId) => '$employees/$employeeId';

  /// Builds the path to a specific attendance document.
  static String attendanceDoc(String attendanceId) =>
      '$attendances/$attendanceId';

  /// Builds the path to a specific shift document.
  static String shiftDoc(String shiftId) => '$shifts/$shiftId';

  /// Builds the sub-collection path for an employee's monthly summaries.
  static String employeeMonthlySummaryCollection(String employeeId) =>
      '$employees/$employeeId/$monthlySummary';
}
