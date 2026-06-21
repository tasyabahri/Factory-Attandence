import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/employee_entity.dart';

/// Contract defining all authentication operations.
abstract interface class AuthRepository {
  /// Authenticates an employee using their ID Karyawan (employee number) and password.
  ///
  /// Returns the authenticated [EmployeeEntity] on success,
  /// or a [Failure] on failure.
  Future<Either<Failure, EmployeeEntity>> login({
    required String employeeNumber,
    required String password,
  });

  /// Terminates the current active employee session.
  Future<Either<Failure, void>> logout();

  /// Retrieves the currently authenticated employee, if any session is active.
  ///
  /// Returns `null` if no user is currently authenticated.
  Future<Either<Failure, EmployeeEntity?>> getCurrentUser();

  /// Fetches all registered employees (Admin only).
  Future<Either<Failure, List<EmployeeEntity>>> getAllEmployees();

  /// Creates a new employee account in Firebase Auth and Firestore.
  Future<Either<Failure, EmployeeEntity>> createEmployee({
    required EmployeeEntity employee,
    required String password,
  });
}
