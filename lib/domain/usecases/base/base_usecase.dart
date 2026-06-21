import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';

/// Abstract base class for all application use-cases.
///
/// Type parameters:
/// - [ReturnType] – the success type returned inside [Either].
/// - [Params]     – the input parameter object. Use [NoParams] when no input
///                  is needed.
///
/// Every concrete use-case MUST override [call] and contain exactly one
/// unit of business logic (Single Responsibility Principle).
///
/// Example:
/// ```dart
/// class GetAttendanceUseCase extends BaseUseCase<AttendanceEntity, GetAttendanceParams> {
///   GetAttendanceUseCase(this._repository);
///   final AttendanceRepository _repository;
///
///   @override
///   Future<Either<Failure, AttendanceEntity>> call(GetAttendanceParams params) =>
///       _repository.getById(params.attendanceId);
/// }
/// ```
abstract class BaseUseCase<ReturnType, Params> {
  const BaseUseCase();

  Future<Either<Failure, ReturnType>> call(Params params);
}

/// Use-case base with no input parameters.
abstract class BaseUseCaseNoParams<ReturnType> {
  const BaseUseCaseNoParams();

  Future<Either<Failure, ReturnType>> call();
}

/// Sentinel class for use-cases that require no parameters.
class NoParams {
  const NoParams();
}
