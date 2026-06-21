import 'package:flutter/material.dart';

import '../../core/themes/app_colors.dart';
import '../../domain/entities/attendance_entity.dart';

/// Compact, color-coded status pill for [AttendanceStatus].
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final AttendanceStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = _resolve(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  static (String label, Color color) _resolve(AttendanceStatus status) {
    return switch (status) {
      AttendanceStatus.present => ('HADIR', AppColors.present),
      AttendanceStatus.late => ('TERLAMBAT', AppColors.late),
      AttendanceStatus.absent => ('ABSEN', AppColors.absent),
      AttendanceStatus.halfDay => ('SETENGAH HARI', AppColors.halfDay),
      AttendanceStatus.leave => ('IZIN', AppColors.leave),
    };
  }
}
