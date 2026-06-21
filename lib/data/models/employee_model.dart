import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/employee_entity.dart';

/// Data-layer model for [EmployeeEntity] with Firestore serialization.
class EmployeeModel extends EmployeeEntity {
  const EmployeeModel({
    required super.id,
    required super.employeeNumber,
    required super.fullName,
    required super.role,
    required super.departmentId,
    required super.shiftId,
    super.email,
    super.phoneNumber,
    super.photoUrl,
    super.isActive,
    super.joinDate,
    super.createdAt,
    super.updatedAt,
  });

  // ── Deserialization ────────────────────────────────────────────────────────

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: json['id'] as String,
      employeeNumber: json['employeeNumber'] as String,
      fullName: json['fullName'] as String,
      role: _parseRole(json['role'] as String?),
      departmentId: json['departmentId'] as String,
      shiftId: json['shiftId'] as String,
      email: json['email'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      photoUrl: json['photoUrl'] as String?,
      isActive: (json['isActive'] as bool?) ?? true,
      joinDate: _parseTimestampNullable(json['joinDate']),
      createdAt: _parseTimestampNullable(json['createdAt']),
      updatedAt: _parseTimestampNullable(json['updatedAt']),
    );
  }

  // ── Serialization ──────────────────────────────────────────────────────────

  Map<String, dynamic> toJson() {
    return {
      'employeeNumber': employeeNumber,
      'fullName': fullName,
      'role': role.name,
      'departmentId': departmentId,
      'shiftId': shiftId,
      if (email != null) 'email': email,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'isActive': isActive,
      if (joinDate != null) 'joinDate': Timestamp.fromDate(joinDate!),
    };
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  static DateTime? _parseTimestampNullable(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static EmployeeRole _parseRole(String? value) {
    return EmployeeRole.values.firstWhere(
      (r) => r.name == value,
      orElse: () => EmployeeRole.operator,
    );
  }
}
