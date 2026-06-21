import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/employee_entity.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/attendance_repository_impl.dart';
import 'auth_provider.dart';
import 'attendance_provider.dart';

// ── Admin Employee State ──────────────────────────────────────────────────────

sealed class AdminEmployeeState {}
class AdminEmployeeLoading extends AdminEmployeeState {}
class AdminEmployeeLoaded extends AdminEmployeeState {
  final List<EmployeeEntity> employees;
  AdminEmployeeLoaded(this.employees);
}
class AdminEmployeeError extends AdminEmployeeState {
  final Failure failure;
  AdminEmployeeError(this.failure);
}

class AdminEmployeeNotifier extends StateNotifier<AdminEmployeeState> {
  AdminEmployeeNotifier({required this.authRepository}) : super(AdminEmployeeLoading()) {
    loadEmployees();
  }

  final AuthRepositoryImpl authRepository;

  Future<void> loadEmployees() async {
    state = AdminEmployeeLoading();
    final result = await authRepository.getAllEmployees();
    state = result.fold(
      (f) => AdminEmployeeError(f),
      (employees) => AdminEmployeeLoaded(employees),
    );
  }

  Future<void> createEmployee({
    required EmployeeEntity employee,
    required String password,
  }) async {
    final result = await authRepository.createEmployee(employee: employee, password: password);
    result.fold(
      (f) {
        // Here we could handle error explicitly or keep state same.
      },
      (newEmp) {
        if (state is AdminEmployeeLoaded) {
          final current = (state as AdminEmployeeLoaded).employees;
          state = AdminEmployeeLoaded([...current, newEmp]);
        }
      },
    );
  }
}

final adminEmployeeProvider = StateNotifierProvider<AdminEmployeeNotifier, AdminEmployeeState>((ref) {
  // Use AuthRepositoryImpl to access the new methods
  final authRepo = ref.watch(authRepositoryProvider) as AuthRepositoryImpl;
  return AdminEmployeeNotifier(authRepository: authRepo);
});

// ── Admin Attendance State ────────────────────────────────────────────────────

sealed class AdminAttendanceState {}
class AdminAttendanceLoading extends AdminAttendanceState {}
class AdminAttendanceLoaded extends AdminAttendanceState {
  final List<AttendanceEntity> attendances;
  AdminAttendanceLoaded(this.attendances);
}
class AdminAttendanceError extends AdminAttendanceState {
  final Failure failure;
  AdminAttendanceError(this.failure);
}

class AdminAttendanceNotifier extends StateNotifier<AdminAttendanceState> {
  AdminAttendanceNotifier({required this.attendanceRepository}) : super(AdminAttendanceLoading()) {
    loadAttendances();
  }

  final AttendanceRepositoryImpl attendanceRepository;

  Future<void> loadAttendances() async {
    state = AdminAttendanceLoading();
    final result = await attendanceRepository.getAll();
    state = result.fold(
      (f) => AdminAttendanceError(f),
      (attendances) {
        // Sort descending by date
        attendances.sort((a, b) => b.date.compareTo(a.date));
        return AdminAttendanceLoaded(attendances);
      },
    );
  }
}

final adminAttendanceProvider = StateNotifierProvider<AdminAttendanceNotifier, AdminAttendanceState>((ref) {
  final attendanceRepo = ref.watch(attendanceRepositoryProvider) as AttendanceRepositoryImpl;
  return AdminAttendanceNotifier(attendanceRepository: attendanceRepo);
});
