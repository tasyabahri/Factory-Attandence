import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/attendance_repository.dart';

/// Data-layer model that maps between Firestore JSON and [AttendanceEntity].
///
/// [AttendanceModel] is exclusively used inside the data layer.
/// The rest of the codebase (domain + presentation) only knows [AttendanceEntity].
class AttendanceModel extends AttendanceEntity {
  const AttendanceModel({
    required super.id,
    required super.employeeId,
    required super.date,
    required super.status,
    super.checkInTime,
    super.checkOutTime,
    super.checkInLocation,
    super.checkOutLocation,
    super.notes,
    super.photoUrl,
    super.workingMinutes,
    super.createdAt,
    super.updatedAt,
  });

  // ── Deserialization (Firestore → Model) ────────────────────────────────────

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'] as String,
      employeeId: json['employeeId'] as String,
      date: _parseTimestamp(json['date']),
      status: _parseStatus(json['status'] as String?),
      checkInTime: _parseTimestampNullable(json['checkInTime']),
      checkOutTime: _parseTimestampNullable(json['checkOutTime']),
      checkInLocation: json['checkInLocation'] as String?,
      checkOutLocation: json['checkOutLocation'] as String?,
      notes: json['notes'] as String?,
      photoUrl: json['photoUrl'] as String?,
      workingMinutes: json['workingMinutes'] as int?,
      createdAt: _parseTimestampNullable(json['createdAt']),
      updatedAt: _parseTimestampNullable(json['updatedAt']),
    );
  }

  // ── Serialization (Model → Firestore) ─────────────────────────────────────

  Map<String, dynamic> toJson() {
    return {
      'employeeId': employeeId,
      'date': Timestamp.fromDate(date),
      'status': status.name,
      if (checkInTime != null) 'checkInTime': Timestamp.fromDate(checkInTime!),
      if (checkOutTime != null)
        'checkOutTime': Timestamp.fromDate(checkOutTime!),
      if (checkInLocation != null) 'checkInLocation': checkInLocation,
      if (checkOutLocation != null) 'checkOutLocation': checkOutLocation,
      if (notes != null) 'notes': notes,
      if (photoUrl != null) 'photoUrl': photoUrl,
      if (workingMinutes != null) 'workingMinutes': workingMinutes,
    };
  }

  // ── Factory from CreateParams ─────────────────────────────────────────────

  factory AttendanceModel.fromCreateParams(CreateAttendanceParams params) {
    final now = params.checkInTime;
    final isLate = now.hour > 7 || (now.hour == 7 && now.minute > 15);
    return AttendanceModel(
      id: '', // will be assigned by Firestore
      employeeId: params.employeeId,
      date: DateTime(now.year, now.month, now.day),
      status: isLate ? AttendanceStatus.late : AttendanceStatus.present,
      checkInTime: now,
      checkInLocation: params.checkInLocation,
      photoUrl: params.photoUrl,
      notes: params.notes,
    );
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  static DateTime _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.parse(value);
    throw FormatException('Cannot parse date from: $value');
  }

  static DateTime? _parseTimestampNullable(dynamic value) {
    if (value == null) return null;
    return _parseTimestamp(value);
  }

  static AttendanceStatus _parseStatus(String? value) {
    return AttendanceStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => AttendanceStatus.absent,
    );
  }
}
