import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../data/repositories/attendance_repository_impl.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../domain/usecases/attendance/get_attendance_usecase.dart';
import '../../domain/usecases/attendance/submit_attendance_usecase.dart';
import '../../core/errors/failures.dart';

// ── Infrastructure Providers ──────────────────────────────────────────────────

/// Provides the singleton Firestore instance.
final firestoreProvider = Provider<FirebaseFirestore>(
  (_) => FirebaseFirestore.instance,
);

/// Provides the concrete [AttendanceRepository] implementation.
final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return AttendanceRepositoryImpl(firestore);
});

// ── Use-Case Providers ────────────────────────────────────────────────────────

final getTodayAttendanceUseCaseProvider =
    Provider<GetTodayAttendanceUseCase>((ref) {
  return GetTodayAttendanceUseCase(ref.watch(attendanceRepositoryProvider));
});

final submitCheckInUseCaseProvider = Provider<SubmitCheckInUseCase>((ref) {
  return SubmitCheckInUseCase(ref.watch(attendanceRepositoryProvider));
});

final submitCheckOutUseCaseProvider = Provider<SubmitCheckOutUseCase>((ref) {
  return SubmitCheckOutUseCase(ref.watch(attendanceRepositoryProvider));
});

// ── State: Today's Attendance ─────────────────────────────────────────────────

/// State representation for a screen that loads a single attendance record.
sealed class AttendanceState {}

class AttendanceInitial extends AttendanceState {}

class AttendanceLoading extends AttendanceState {}

class AttendanceLoaded extends AttendanceState {
  AttendanceLoaded(this.attendance);
  final AttendanceEntity? attendance;
}

class AttendanceError extends AttendanceState {
  AttendanceError(this.failure);
  final Failure failure;
}

/// [StateNotifier] that manages loading today's attendance for [employeeId].
class AttendanceNotifier extends StateNotifier<AttendanceState> {
  AttendanceNotifier({
    required this.employeeId,
    required this.getTodayAttendance,
    required this.submitCheckIn,
    required this.submitCheckOut,
  }) : super(AttendanceInitial());

  final String employeeId;
  final GetTodayAttendanceUseCase getTodayAttendance;
  final SubmitCheckInUseCase submitCheckIn;
  final SubmitCheckOutUseCase submitCheckOut;

  /// Loads today's attendance record from the repository.
  Future<void> loadTodayAttendance() async {
    state = AttendanceLoading();
    final result = await getTodayAttendance(
      GetTodayAttendanceParams(employeeId: employeeId),
    );
    state = result.fold(
      (failure) => AttendanceError(failure),
      (attendance) => AttendanceLoaded(attendance),
    );
  }

  /// Submits a check-in for the current moment.
  Future<void> checkIn({
    required String location,
    String? photoUrl,
  }) async {
    state = AttendanceLoading();
    final result = await submitCheckIn(
      SubmitCheckInParams(employeeId: employeeId, checkInLocation: location, photoUrl: photoUrl),
    );
    state = result.fold(
      (failure) => AttendanceError(failure),
      (attendance) => AttendanceLoaded(attendance),
    );
  }

  /// Submits a check-out for the current attendance record.
  Future<void> checkOut({
    required String attendanceId,
    required String location,
  }) async {
    state = AttendanceLoading();
    final result = await submitCheckOut(
      SubmitCheckOutParams(
        attendanceId: attendanceId,
        checkOutLocation: location,
      ),
    );
    state = result.fold(
      (failure) => AttendanceError(failure),
      (attendance) => AttendanceLoaded(attendance),
    );
  }
}

/// Family provider: create one [AttendanceNotifier] per [employeeId].
final attendanceProvider = StateNotifierProvider.family<
    AttendanceNotifier, AttendanceState, String>((ref, employeeId) {
  return AttendanceNotifier(
    employeeId: employeeId,
    getTodayAttendance: ref.watch(getTodayAttendanceUseCaseProvider),
    submitCheckIn: ref.watch(submitCheckInUseCaseProvider),
    submitCheckOut: ref.watch(submitCheckOutUseCaseProvider),
  );
});
