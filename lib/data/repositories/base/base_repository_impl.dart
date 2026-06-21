import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';

import '../../../core/errors/exceptions.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/repositories/base/base_repository_interface.dart';

/// Generic Firestore repository implementation.
///
/// Provides full CRUD + real-time stream support for any Firestore collection
/// by accepting mapper functions that convert between [Map<String, dynamic>]
/// (Firestore documents) and your domain [Entity] type.
///
/// ## Usage
///
/// Extend this class in your concrete repository implementation:
///
/// ```dart
/// class AttendanceRepositoryImpl
///     extends BaseRepositoryImpl<AttendanceEntity, CreateAttendanceParams, UpdateAttendanceParams>
///     implements AttendanceRepository {
///
///   AttendanceRepositoryImpl(FirebaseFirestore firestore)
///     : super(
///         firestore: firestore,
///         collectionPath: FirestorePaths.attendances,
///         fromJson: AttendanceModel.fromJson,
///         toJsonCreate: (p) => AttendanceModel.fromCreateParams(p).toJson(),
///         toJsonUpdate: (p) => { 'checkOutTime': p.checkOutTime.toIso8601String(), ... },
///       );
///
///   // override attendance-specific methods...
/// }
/// ```
abstract class BaseRepositoryImpl<Entity, CreateParams, UpdateParams>
    implements BaseRepositoryInterface<Entity, CreateParams, UpdateParams> {
  BaseRepositoryImpl({
    required this.firestore,
    required this.collectionPath,
    required this.fromJson,
    required this.toJsonCreate,
    required this.toJsonUpdate,
  });

  /// The Firestore instance – injected so the class is unit-testable with mocks.
  final FirebaseFirestore firestore;

  /// The Firestore collection path, e.g. `'attendances'`.
  final String collectionPath;

  /// Converts a Firestore document snapshot map → [Entity].
  final Entity Function(Map<String, dynamic> json) fromJson;

  /// Converts [CreateParams] → a Firestore-compatible map for write operations.
  final Map<String, dynamic> Function(CreateParams params) toJsonCreate;

  /// Converts [UpdateParams] → a partial map for Firestore `update()`.
  final Map<String, dynamic> Function(UpdateParams params) toJsonUpdate;

  // ── Internal helpers ───────────────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> get _collection =>
      firestore.collection(collectionPath);

  /// Converts a [DocumentSnapshot] to [Entity], injecting the document ID.
  Entity _mapSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null) throw const NotFoundException();
    return fromJson({'id': snapshot.id, ...data});
  }

  /// Wraps async repository calls in a try/catch, converting exceptions to [Failure]s.
  Future<Either<Failure, T>> _safeCall<T>(
    Future<T> Function() action,
  ) async {
    try {
      return Right(await action());
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(message: e.message));
    } on ParseException catch (e) {
      return Left(ParseFailure(message: e.message));
    } on AlreadyCheckedInException catch (e) {
      return Left(AlreadyCheckedInFailure(message: e.message));
    } on FirebaseException catch (e) {
      // Map well-known Firebase error codes to domain failures.
      return switch (e.code) {
        'permission-denied' || 'unauthenticated' =>
          Left(UnauthorizedFailure(message: e.message ?? 'Unauthorized')),
        'not-found' => Left(NotFoundFailure(message: e.message)),
        _ => Left(ServerFailure(message: e.message ?? 'Firebase error: ${e.code}')),
      };
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  // ── BaseRepositoryInterface implementation ─────────────────────────────────

  @override
  Future<Either<Failure, Entity>> create(CreateParams params) => _safeCall(
    () async {
      final data = toJsonCreate(params);
      data['createdAt'] = FieldValue.serverTimestamp();
      data['updatedAt'] = FieldValue.serverTimestamp();
      final docRef = await _collection.add(data);
      final snapshot = await docRef.get();
      return _mapSnapshot(snapshot);
    },
  );

  @override
  Future<Either<Failure, Entity>> getById(String id) => _safeCall(
    () async {
      final snapshot = await _collection.doc(id).get();
      if (!snapshot.exists) throw NotFoundException(message: 'Document $id not found.');
      return _mapSnapshot(snapshot);
    },
  );

  @override
  Future<Either<Failure, List<Entity>>> getAll() => _safeCall(
    () async {
      final querySnapshot = await _collection.get();
      return querySnapshot.docs.map(_mapSnapshot).toList();
    },
  );

  @override
  Future<Either<Failure, Entity>> update(
    String id,
    UpdateParams params,
  ) => _safeCall(
    () async {
      final data = toJsonUpdate(params);
      data['updatedAt'] = FieldValue.serverTimestamp();
      await _collection.doc(id).update(data);
      final snapshot = await _collection.doc(id).get();
      return _mapSnapshot(snapshot);
    },
  );

  @override
  Future<Either<Failure, bool>> delete(String id) => _safeCall(
    () async {
      await _collection.doc(id).delete();
      return true;
    },
  );

  @override
  Stream<Entity?> watchById(String id) => _collection
      .doc(id)
      .snapshots()
      .map((snapshot) => snapshot.exists ? _mapSnapshot(snapshot) : null);

  @override
  Stream<List<Entity>> watchAll() => _collection
      .snapshots()
      .map((querySnapshot) => querySnapshot.docs.map(_mapSnapshot).toList());
}
