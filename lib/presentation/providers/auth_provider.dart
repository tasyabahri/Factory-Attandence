import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/errors/failures.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/employee_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth/get_current_user_usecase.dart';
import '../../domain/usecases/auth/login_usecase.dart';
import '../../domain/usecases/auth/logout_usecase.dart';
import '../../domain/usecases/base/base_usecase.dart';

// ── Infrastructure Providers ──────────────────────────────────────────────────

/// Provides the concrete [AuthRepository] implementation.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    firebaseAuth: firebase_auth.FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
  );
});

// ── Use-Case Providers ────────────────────────────────────────────────────────

final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.watch(authRepositoryProvider));
});

final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  return LogoutUseCase(ref.watch(authRepositoryProvider));
});

final getCurrentUserUseCaseProvider = Provider<GetCurrentUserUseCase>((ref) {
  return GetCurrentUserUseCase(ref.watch(authRepositoryProvider));
});

// ── State: Auth State ──────────────────────────────────────────────────────────

/// State representation for authentication status.
sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  final EmployeeEntity employee;
  const Authenticated(this.employee);
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}

class AuthError extends AuthState {
  final Failure failure;
  const AuthError(this.failure);
}

/// [StateNotifier] that manages the active authentication session.
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier({
    required this.loginUseCase,
    required this.logoutUseCase,
    required this.getCurrentUserUseCase,
  }) : super(const AuthInitial());

  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;

  /// Checks if there is an active user session in Firebase.
  Future<void> checkCurrentSession() async {
    state = const AuthLoading();
    final result = await getCurrentUserUseCase(const NoParams());
    state = result.fold(
      (failure) => AuthError(failure),
      (employee) {
        if (employee != null) {
          return Authenticated(employee);
        } else {
          return const Unauthenticated();
        }
      },
    );
  }

  /// Logs in the employee with the provided employee ID (ID Karyawan) and password.
  Future<void> login(String employeeNumber, String password) async {
    state = const AuthLoading();
    final result = await loginUseCase(
      LoginParams(employeeNumber: employeeNumber, password: password),
    );
    state = result.fold(
      (failure) => AuthError(failure),
      (employee) => Authenticated(employee),
    );
  }

  /// Logs out the currently active employee session.
  Future<void> logout() async {
    state = const AuthLoading();
    final result = await logoutUseCase(const NoParams());
    state = result.fold(
      (failure) => AuthError(failure),
      (_) => const Unauthenticated(),
    );
  }
}

/// Provider that exposes the [AuthNotifier] and current [AuthState].
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    loginUseCase: ref.watch(loginUseCaseProvider),
    logoutUseCase: ref.watch(logoutUseCaseProvider),
    getCurrentUserUseCase: ref.watch(getCurrentUserUseCaseProvider),
  );
});
