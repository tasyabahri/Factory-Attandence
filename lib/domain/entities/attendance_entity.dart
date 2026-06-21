import 'package:equatable/equatable.dart';

/// Attendance status in the domain layer.
enum AttendanceStatus {
  present,  // Hadir tepat waktu
  late,     // Terlambat
  absent,   // Tidak hadir
  halfDay,  // Setengah hari
  leave,    // Izin / Cuti
}

/// Pure domain entity representing a single attendance record.
///
/// This class is framework-agnostic: it has no Firestore, JSON, or Flutter
/// dependencies. The only dependency is [Equatable] for value equality.
///
/// The data layer's [AttendanceModel] extends or maps to this entity.
class AttendanceEntity extends Equatable {
  const AttendanceEntity({
    required this.id,
    required this.employeeId,
    required this.date,
    required this.status,
    this.checkInTime,
    this.checkOutTime,
    this.checkInLocation,
    this.checkOutLocation,
    this.notes,
    this.photoUrl,
    this.workingMinutes,
    this.createdAt,
    this.updatedAt,
  });

  /// Firestore document ID.
  final String id;

  /// Foreign key referencing the [EmployeeEntity.id].
  final String employeeId;

  /// Calendar date of this attendance record (time set to midnight).
  final DateTime date;

  /// Computed attendance status.
  final AttendanceStatus status;

  /// Timestamp when the employee checked in. Nullable if absent.
  final DateTime? checkInTime;

  /// Timestamp when the employee checked out. Nullable if still on shift.
  final DateTime? checkOutTime;

  /// GPS location at check-in time `"lat,lng"`.
  final String? checkInLocation;

  /// GPS location at check-out time `"lat,lng"`.
  final String? checkOutLocation;

  /// Optional textual note (reason for late / absence).
  final String? notes;

  /// URL of the selfie photo taken at check-in.
  final String? photoUrl;

  /// Total working time in minutes (null if not yet checked out).
  final int? workingMinutes;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  // ── Derived helpers ────────────────────────────────────────────────────────

  bool get hasCheckedIn => checkInTime != null;
  bool get hasCheckedOut => checkOutTime != null;
  bool get isComplete => hasCheckedIn && hasCheckedOut;

  // ── Value equality via Equatable ──────────────────────────────────────────
  @override
  List<Object?> get props => [
    id,
    employeeId,
    date,
    status,
    checkInTime,
    checkOutTime,
    checkInLocation,
    checkOutLocation,
    notes,
    photoUrl,
    workingMinutes,
    createdAt,
    updatedAt,
  ];

  AttendanceEntity copyWith({
    String? id,
    String? employeeId,
    DateTime? date,
    AttendanceStatus? status,
    DateTime? checkInTime,
    DateTime? checkOutTime,
    String? checkInLocation,
    String? checkOutLocation,
    String? notes,
    String? photoUrl,
    int? workingMinutes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AttendanceEntity(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      date: date ?? this.date,
      status: status ?? this.status,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      checkInLocation: checkInLocation ?? this.checkInLocation,
      checkOutLocation: checkOutLocation ?? this.checkOutLocation,
      notes: notes ?? this.notes,
      photoUrl: photoUrl ?? this.photoUrl,
      workingMinutes: workingMinutes ?? this.workingMinutes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
