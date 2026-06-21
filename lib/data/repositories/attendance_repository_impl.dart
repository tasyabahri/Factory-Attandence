import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';

import '../../core/constants/firestore_paths.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../models/attendance_model.dart';
import 'base/base_repository_impl.dart';

/// Concrete implementation of [AttendanceRepository] using Firestore.
///
/// Extends [BaseRepositoryImpl] to inherit all standard CRUD operations,
/// then adds attendance-specific queries.
class AttendanceRepositoryImpl
    extends BaseRepositoryImpl<
      AttendanceEntity,
      CreateAttendanceParams,
      UpdateAttendanceParams
    >
    implements AttendanceRepository {
  AttendanceRepositoryImpl(FirebaseFirestore firestore)
    : super(
        firestore: firestore,
        collectionPath: FirestorePaths.attendances,
        fromJson: AttendanceModel.fromJson,
        toJsonCreate: (params) =>
            AttendanceModel.fromCreateParams(params).toJson(),
        toJsonUpdate: (params) => <String, dynamic>{
          'checkOutTime': Timestamp.fromDate(params.checkOutTime),
          'checkOutLocation': params.checkOutLocation,
          if (params.notes != null) 'notes': params.notes,
        },
      );

  // ── Attendance-specific queries ────────────────────────────────────────────

  @override
  Future<Either<Failure, AttendanceEntity?>> getByEmployeeAndDate({
    required String employeeId,
    required DateTime date,
  }) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

      final snapshot = await firestore
          .collection(FirestorePaths.attendances)
          .where('employeeId', isEqualTo: employeeId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return const Right(null);

      final doc = snapshot.docs.first;
      return Right(AttendanceModel.fromJson({'id': doc.id, ...doc.data()}));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Firestore error'));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<AttendanceEntity>>> getByEmployeeAndDateRange({
    required String employeeId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final snapshot = await firestore
          .collection(FirestorePaths.attendances)
          .where('employeeId', isEqualTo: employeeId)
          .where(
            'date',
            isGreaterThanOrEqualTo: Timestamp.fromDate(
              DateTime(startDate.year, startDate.month, startDate.day),
            ),
          )
          .where(
            'date',
            isLessThanOrEqualTo: Timestamp.fromDate(
              DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59),
            ),
          )
          .orderBy('date', descending: true)
          .get();

      final entities = snapshot.docs
          .map((doc) => AttendanceModel.fromJson({'id': doc.id, ...doc.data()}))
          .toList();

      return Right(entities);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Firestore error'));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Stream<AttendanceEntity?> watchTodayAttendance(String employeeId) {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return firestore
        .collection(FirestorePaths.attendances)
        .where('employeeId', isEqualTo: employeeId)
        .where('date',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
        .limit(1)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) return null;
          final doc = snapshot.docs.first;
          return AttendanceModel.fromJson({'id': doc.id, ...doc.data()});
        });
  }

  @override
  Future<Either<Failure, Map<AttendanceStatus, int>>> getMonthlySummary({
    required String employeeId,
    required DateTime month,
  }) async {
    try {
      final startOfMonth = DateTime(month.year, month.month, 1);
      final endOfMonth = DateTime(month.year, month.month + 1, 0, 23, 59, 59);

      final snapshot = await firestore
          .collection(FirestorePaths.attendances)
          .where('employeeId', isEqualTo: employeeId)
          .where('date',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfMonth))
          .get();

      // Initialize all statuses at 0
      final summary = <AttendanceStatus, int>{
        for (final s in AttendanceStatus.values) s: 0,
      };

      for (final doc in snapshot.docs) {
        final statusStr = doc.data()['status'] as String?;
        final status = AttendanceStatus.values.firstWhere(
          (s) => s.name == statusStr,
          orElse: () => AttendanceStatus.absent,
        );
        summary[status] = (summary[status] ?? 0) + 1;
      }

      return Right(summary);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Firestore error'));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
