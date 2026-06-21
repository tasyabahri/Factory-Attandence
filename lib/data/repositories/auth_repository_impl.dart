import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:dartz/dartz.dart';

import '../../core/constants/firestore_paths.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/employee_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/employee_model.dart';
import 'package:uuid/uuid.dart';

class AuthRepositoryImpl implements AuthRepository {
  final firebase_auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRepositoryImpl({
    firebase_auth.FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _employeesCollection =>
      _firestore.collection(FirestorePaths.employees);

  @override
  Future<Either<Failure, EmployeeEntity>> login({
    required String employeeNumber,
    required String password,
  }) async {
    try {
      // 1. Search for the employee document with the given employeeNumber (ID Karyawan)
      final querySnapshot = await _employeesCollection
          .where('employeeNumber', isEqualTo: employeeNumber.trim())
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return const Left(NotFoundFailure(message: 'ID Karyawan tidak terdaftar.'));
      }

      final doc = querySnapshot.docs.first;
      final email = doc.data()['email'] as String?;

      if (email == null || email.isEmpty) {
        return const Left(UnauthorizedFailure(
          message: 'Akun ini tidak memiliki email yang terdaftar.',
        ));
      }

      // 2. Perform Firebase Authentication using the retrieved email and user password
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 3. Return the mapped EmployeeEntity
      final employee = EmployeeModel.fromJson({'id': doc.id, ...doc.data()});
      return Right(employee);
    } on firebase_auth.FirebaseAuthException catch (e) {
      return Left(ServerFailure(
        message: _mapFirebaseAuthErrorCode(e.code),
      ));
    } catch (e) {
      return Left(UnknownFailure(message: 'Terjadi kesalahan: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _firebaseAuth.signOut();
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(message: 'Gagal keluar: $e'));
    }
  }

  @override
  Future<Either<Failure, EmployeeEntity?>> getCurrentUser() async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) return const Right(null);

      // Find the employee document in Firestore matching the logged-in email
      final querySnapshot = await _employeesCollection
          .where('email', isEqualTo: currentUser.email)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) return const Right(null);

      final doc = querySnapshot.docs.first;
      final employee = EmployeeModel.fromJson({'id': doc.id, ...doc.data()});
      return Right(employee);
    } catch (e) {
      return Left(UnknownFailure(message: 'Gagal mengambil sesi aktif: $e'));
    }
  }

  @override
  Future<Either<Failure, List<EmployeeEntity>>> getAllEmployees() async {
    try {
      final snapshot = await _employeesCollection.get();
      final employees = snapshot.docs.map((doc) {
        return EmployeeModel.fromJson({'id': doc.id, ...doc.data()});
      }).toList();
      return Right(employees);
    } catch (e) {
      return Left(UnknownFailure(message: 'Gagal memuat karyawan: $e'));
    }
  }

  @override
  Future<Either<Failure, EmployeeEntity>> createEmployee({
    required EmployeeEntity employee,
    required String password,
  }) async {
    try {
      // 1. Create user in Firebase Auth
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: employee.email!,
        password: password,
      );

      // 2. Save profile in Firestore
      final newDoc = _employeesCollection.doc();
      final employeeModel = EmployeeModel(
        id: newDoc.id,
        employeeNumber: employee.employeeNumber,
        fullName: employee.fullName,
        role: employee.role,
        departmentId: employee.departmentId,
        shiftId: employee.shiftId,
        email: employee.email,
        phoneNumber: employee.phoneNumber,
        isActive: employee.isActive,
      );

      final data = employeeModel.toJson();
      data['createdAt'] = FieldValue.serverTimestamp();
      data['updatedAt'] = FieldValue.serverTimestamp();
      
      await newDoc.set(data);

      return Right(employeeModel);
    } on firebase_auth.FirebaseAuthException catch (e) {
      return Left(ServerFailure(message: _mapFirebaseAuthErrorCode(e.code)));
    } catch (e) {
      return Left(UnknownFailure(message: 'Gagal membuat karyawan: $e'));
    }
  }

  /// Maps Firebase Auth error codes to user-friendly Indonesian messages.
  String _mapFirebaseAuthErrorCode(String code) {
    return switch (code) {
      'invalid-email' => 'Format email akun tidak valid.',
      'user-disabled' => 'Akun karyawan telah dinonaktifkan oleh admin.',
      'user-not-found' => 'Akun karyawan tidak ditemukan.',
      'wrong-password' => 'Kata sandi yang dimasukkan salah.',
      'invalid-credential' => 'ID Karyawan atau kata sandi salah.',
      'network-request-failed' => 'Koneksi internet terputus. Silakan coba lagi.',
      _ => 'Otentikasi gagal: $code',
    };
  }

  /// Seeds dummy employee accounts into Firebase Auth and Firestore if they don't already exist.
  /// Used for local development and demonstration.
  Future<void> seedDummyEmployees() async {
    final List<Map<String, dynamic>> dummyEmployees = [
      {
        'employeeNumber': 'EMP-001',
        'fullName': 'Budi Santoso',
        'email': 'budi@factory.com',
        'password': 'password123',
        'role': 'operator',
        'departmentId': 'dept-production',
        'shiftId': 'shift-morning',
        'isActive': true,
      },
      {
        'employeeNumber': 'EMP-002',
        'fullName': 'Siti Rahma',
        'email': 'siti@factory.com',
        'password': 'password123',
        'role': 'supervisor',
        'departmentId': 'dept-qc',
        'shiftId': 'shift-morning',
        'isActive': true,
      },
      {
        'employeeNumber': 'EMP-003',
        'fullName': 'Agus Admin',
        'email': 'admin@factory.com',
        'password': 'password123',
        'role': 'admin',
        'departmentId': 'dept-hr',
        'shiftId': 'shift-morning',
        'isActive': true,
      }
    ];

    for (final dummy in dummyEmployees) {
      try {
        final email = dummy['email'] as String;
        final employeeNumber = dummy['employeeNumber'] as String;

        // 1. Check if employee already exists in Firestore
        final docQuery = await _employeesCollection
            .where('employeeNumber', isEqualTo: employeeNumber)
            .limit(1)
            .get();

        if (docQuery.docs.isEmpty) {
          print('[SEED] Seeding employee account: $employeeNumber...');

          // 2. Attempt to create the user in Firebase Auth
          try {
            await _firebaseAuth.createUserWithEmailAndPassword(
              email: email,
              password: dummy['password'] as String,
            );
            print('[SEED] Firebase Auth user created for $email.');
          } on firebase_auth.FirebaseAuthException catch (e) {
            if (e.code == 'email-already-in-use') {
              print('[SEED] Auth account already exists for $email. Skipping creation.');
            } else {
              print('[SEED] Error creating Auth account for $email: ${e.message}');
              rethrow;
            }
          }

          // 3. Write profile details to Firestore
          final data = Map<String, dynamic>.from(dummy)..remove('password');
          data['createdAt'] = FieldValue.serverTimestamp();
          data['updatedAt'] = FieldValue.serverTimestamp();
          
          await _employeesCollection.add(data);
          print('[SEED] Firestore profile created for $employeeNumber.');
        } else {
          print('[SEED] Employee $employeeNumber already exists. No seeding needed.');
        }
      } catch (e) {
        print('[SEED] Error seeding dummy employee ${dummy['employeeNumber']}: $e');
      }
    }
  }
}
