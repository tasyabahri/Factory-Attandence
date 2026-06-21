import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/firestore_paths.dart';
import '../../models/attendance_model.dart';

/// Remote data source for attendance records.
///
/// Provides raw Firestore operations used exclusively by [AttendanceRepositoryImpl].
/// Does NOT return domain entities directly – always returns models (or throws exceptions).
///
/// The repository is responsible for:
/// 1. Calling these methods.
/// 2. Catching exceptions and converting them to [Failure] objects.
abstract interface class AttendanceRemoteDataSource {
  Future<AttendanceModel> create(Map<String, dynamic> data);
  Future<AttendanceModel> getById(String id);
  Future<List<AttendanceModel>> getAll();
  Future<AttendanceModel> update(String id, Map<String, dynamic> data);
  Future<void> delete(String id);
  Future<AttendanceModel?> getByEmployeeAndDate(
    String employeeId,
    DateTime date,
  );
  Stream<AttendanceModel?> watchTodayAttendance(String employeeId);
}

/// Firebase Firestore implementation of [AttendanceRemoteDataSource].
class AttendanceRemoteDataSourceImpl implements AttendanceRemoteDataSource {
  const AttendanceRemoteDataSourceImpl(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(FirestorePaths.attendances);

  AttendanceModel _mapDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      AttendanceModel.fromJson({'id': doc.id, ...?doc.data()});

  @override
  Future<AttendanceModel> create(Map<String, dynamic> data) async {
    final ref = await _collection.add(data);
    final snapshot = await ref.get();
    return _mapDoc(snapshot);
  }

  @override
  Future<AttendanceModel> getById(String id) async {
    final snapshot = await _collection.doc(id).get();
    return _mapDoc(snapshot);
  }

  @override
  Future<List<AttendanceModel>> getAll() async {
    final snapshot = await _collection.get();
    return snapshot.docs.map(_mapDoc).toList();
  }

  @override
  Future<AttendanceModel> update(String id, Map<String, dynamic> data) async {
    await _collection.doc(id).update(data);
    final snapshot = await _collection.doc(id).get();
    return _mapDoc(snapshot);
  }

  @override
  Future<void> delete(String id) => _collection.doc(id).delete();

  @override
  Future<AttendanceModel?> getByEmployeeAndDate(
    String employeeId,
    DateTime date,
  ) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final snapshot = await _collection
        .where('employeeId', isEqualTo: employeeId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return _mapDoc(snapshot.docs.first);
  }

  @override
  Stream<AttendanceModel?> watchTodayAttendance(String employeeId) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return _collection
        .where('employeeId', isEqualTo: employeeId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
        .limit(1)
        .snapshots()
        .map((s) => s.docs.isEmpty ? null : _mapDoc(s.docs.first));
  }
}
