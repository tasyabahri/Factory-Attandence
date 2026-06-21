import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/attendance_entity.dart';
import 'base/base_repository_interface.dart';

// ── Parameter objects ──────────────────────────────────────────────────────────

/// Parameters required to create a new attendance check-in record.
class CreateAttendanceParams {
  const CreateAttendanceParams({
    required this.employeeId,
    required this.checkInTime,
    required this.checkInLocation,
    this.photoUrl,
    this.notes,
  });

  final String employeeId;
  final DateTime checkInTime;
  final String checkInLocation;
  final String? photoUrl;
  final String? notes;
}

/// Parameters required to update an existing attendance record (check-out).
class UpdateAttendanceParams {
  const UpdateAttendanceParams({
    required this.checkOutTime,
    required this.checkOutLocation,
    this.notes,
  });

  final DateTime checkOutTime;
  final String checkOutLocation;
  final String? notes;
}

// ── Repository interface ───────────────────────────────────────────────────────

/// Defines all attendance-related data operations.
///
/// Extends [BaseRepositoryInterface] with attendance-specific queries such as
/// fetching by employee + date, or streaming today's attendance.
abstract interface class AttendanceRepository
    implements BaseRepositoryInterface<
      AttendanceEntity,
      CreateAttendanceParams,
      UpdateAttendanceParams
    > {
  // ── Attendance-specific queries ────────────────────────────────────────────

  /// Returns the attendance record for [employeeId] on [date], or null if absent.
  Future<Either<Failure, AttendanceEntity?>> getByEmployeeAndDate({
    required String employeeId,
    required DateTime date,
  });

  /// Returns all attendance records for [employeeId] within a date range.
  Future<Either<Failure, List<AttendanceEntity>>> getByEmployeeAndDateRange({
    required String employeeId,
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Streams the today's attendance record for [employeeId] in real-time.
  Stream<AttendanceEntity?> watchTodayAttendance(String employeeId);

  /// Returns the count of each status type for [employeeId] within [month].
  Future<Either<Failure, Map<AttendanceStatus, int>>> getMonthlySummary({
    required String employeeId,
    required DateTime month,
  });
}
