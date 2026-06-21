import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';
import '../../entities/attendance_entity.dart';
import '../../repositories/attendance_repository.dart';
import '../base/base_usecase.dart';

/// Parameter object for [SubmitCheckInUseCase].
class SubmitCheckInParams {
  const SubmitCheckInParams({
    required this.employeeId,
    required this.checkInLocation,
    this.photoUrl,
    this.notes,
  });

  final String employeeId;
  final String checkInLocation;
  final String? photoUrl;
  final String? notes;
}

/// Parameter object for [SubmitCheckOutUseCase].
class SubmitCheckOutParams {
  const SubmitCheckOutParams({
    required this.attendanceId,
    required this.checkOutLocation,
    this.notes,
  });

  final String attendanceId;
  final String checkOutLocation;
  final String? notes;
}

/// Records a new check-in attendance entry for the current moment.
///
/// Business rule: only one check-in is allowed per employee per day.
/// The repository implementation is responsible for enforcing this constraint.
class SubmitCheckInUseCase
    extends BaseUseCase<AttendanceEntity, SubmitCheckInParams> {
  const SubmitCheckInUseCase(this._repository);

  final AttendanceRepository _repository;

  @override
  Future<Either<Failure, AttendanceEntity>> call(
    SubmitCheckInParams params,
  ) => _repository.create(
    CreateAttendanceParams(
      employeeId: params.employeeId,
      checkInTime: DateTime.now(),
      checkInLocation: params.checkInLocation,
      photoUrl: params.photoUrl,
      notes: params.notes,
    ),
  );
}

/// Updates the today's attendance record with the check-out timestamp.
class SubmitCheckOutUseCase
    extends BaseUseCase<AttendanceEntity, SubmitCheckOutParams> {
  const SubmitCheckOutUseCase(this._repository);

  final AttendanceRepository _repository;

  @override
  Future<Either<Failure, AttendanceEntity>> call(
    SubmitCheckOutParams params,
  ) => _repository.update(
    params.attendanceId,
    UpdateAttendanceParams(
      checkOutTime: DateTime.now(),
      checkOutLocation: params.checkOutLocation,
      notes: params.notes,
    ),
  );
}
