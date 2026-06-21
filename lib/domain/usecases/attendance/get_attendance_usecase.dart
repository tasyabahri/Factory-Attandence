import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';
import '../../entities/attendance_entity.dart';
import '../../repositories/attendance_repository.dart';
import '../base/base_usecase.dart';

/// Parameter object for [GetAttendanceUseCase].
class GetAttendanceParams {
  const GetAttendanceParams({required this.attendanceId});
  final String attendanceId;
}

/// Retrieves a single [AttendanceEntity] by its Firestore document ID.
///
/// Belongs to the **domain** layer — it holds no Firestore / HTTP logic.
/// All infrastructure concerns are delegated to [AttendanceRepository].
class GetAttendanceUseCase
    extends BaseUseCase<AttendanceEntity, GetAttendanceParams> {
  const GetAttendanceUseCase(this._repository);

  final AttendanceRepository _repository;

  @override
  Future<Either<Failure, AttendanceEntity>> call(
    GetAttendanceParams params,
  ) => _repository.getById(params.attendanceId);
}

// ── Convenience: fetch today's attendance for an employee ──────────────────────

/// Parameter object for [GetTodayAttendanceUseCase].
class GetTodayAttendanceParams {
  const GetTodayAttendanceParams({required this.employeeId});
  final String employeeId;
}

/// Retrieves the attendance record for the current calendar day.
class GetTodayAttendanceUseCase
    extends BaseUseCase<AttendanceEntity?, GetTodayAttendanceParams> {
  const GetTodayAttendanceUseCase(this._repository);

  final AttendanceRepository _repository;

  @override
  Future<Either<Failure, AttendanceEntity?>> call(
    GetTodayAttendanceParams params,
  ) => _repository.getByEmployeeAndDate(
    employeeId: params.employeeId,
    date: DateTime.now(),
  );
}
