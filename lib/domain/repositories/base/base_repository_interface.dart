import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';

/// Generic contract for any repository that performs CRUD operations.
///
/// Type parameters:
/// - [Entity]  – the domain entity returned by read operations.
/// - [CreateParams] – the parameter object used when creating a record.
/// - [UpdateParams] – the parameter object used when updating a record.
///
/// All methods return [Either<Failure, T>] to make error handling explicit and
/// avoid throwing exceptions across layer boundaries (Railway-Oriented style).
///
/// Usage example:
/// ```dart
/// abstract class AttendanceRepository
///     extends BaseRepositoryInterface<AttendanceEntity, CreateAttendanceParams, UpdateAttendanceParams> { … }
/// ```
abstract interface class BaseRepositoryInterface<Entity, CreateParams,
    UpdateParams> {
  // ── Create ─────────────────────────────────────────────────────────────────

  /// Persists a new [Entity] and returns the created record.
  Future<Either<Failure, Entity>> create(CreateParams params);

  // ── Read ───────────────────────────────────────────────────────────────────

  /// Fetches a single [Entity] by its unique [id].
  Future<Either<Failure, Entity>> getById(String id);

  /// Fetches all [Entity] records matching optional filter/sort criteria.
  ///
  /// Concrete implementations may add additional query parameters by
  /// overriding or extending with named parameters.
  Future<Either<Failure, List<Entity>>> getAll();

  // ── Update ─────────────────────────────────────────────────────────────────

  /// Updates the [Entity] identified by [id] using [params].
  Future<Either<Failure, Entity>> update(String id, UpdateParams params);

  // ── Delete ─────────────────────────────────────────────────────────────────

  /// Permanently deletes the [Entity] with the given [id].
  ///
  /// Returns [Right(true)] on success.
  Future<Either<Failure, bool>> delete(String id);

  // ── Stream / Real-time ────────────────────────────────────────────────────

  /// Emits the [Entity] with the given [id] whenever it changes in Firestore.
  Stream<Entity?> watchById(String id);

  /// Emits the full collection list whenever any document changes.
  Stream<List<Entity>> watchAll();
}
