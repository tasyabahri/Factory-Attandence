import 'package:equatable/equatable.dart';

/// Employee role within the factory.
enum EmployeeRole { operator, supervisor, manager, admin }

/// Pure domain entity representing a factory employee.
///
/// All fields reflect the canonical shape of employee data in the domain.
/// No JSON or Firestore concepts appear here.
class EmployeeEntity extends Equatable {
  const EmployeeEntity({
    required this.id,
    required this.employeeNumber,
    required this.fullName,
    required this.role,
    required this.departmentId,
    required this.shiftId,
    this.email,
    this.phoneNumber,
    this.photoUrl,
    this.isActive = true,
    this.joinDate,
    this.createdAt,
    this.updatedAt,
  });

  /// Firestore document ID (auto-generated UUID).
  final String id;

  /// Human-readable employee number (e.g. "EMP-0042").
  final String employeeNumber;

  final String fullName;
  final EmployeeRole role;

  /// Reference to the [Department] document ID.
  final String departmentId;

  /// Reference to the assigned [Shift] document ID.
  final String shiftId;

  final String? email;
  final String? phoneNumber;
  final String? photoUrl;
  final bool isActive;
  final DateTime? joinDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    id,
    employeeNumber,
    fullName,
    role,
    departmentId,
    shiftId,
    email,
    phoneNumber,
    photoUrl,
    isActive,
    joinDate,
  ];

  EmployeeEntity copyWith({
    String? id,
    String? employeeNumber,
    String? fullName,
    EmployeeRole? role,
    String? departmentId,
    String? shiftId,
    String? email,
    String? phoneNumber,
    String? photoUrl,
    bool? isActive,
    DateTime? joinDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EmployeeEntity(
      id: id ?? this.id,
      employeeNumber: employeeNumber ?? this.employeeNumber,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      departmentId: departmentId ?? this.departmentId,
      shiftId: shiftId ?? this.shiftId,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      isActive: isActive ?? this.isActive,
      joinDate: joinDate ?? this.joinDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
