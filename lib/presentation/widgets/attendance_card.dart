import 'package:flutter/material.dart';

import '../../core/themes/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/entities/attendance_entity.dart';
import 'status_badge.dart';

/// A card widget displaying a single attendance record's details.
///
/// Pass `attendance: null` to show a "belum absen" empty state.
class AttendanceCard extends StatelessWidget {
  const AttendanceCard({super.key, required this.attendance});

  final AttendanceEntity? attendance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (attendance == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.textDisabled.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.event_busy_outlined,
                  color: AppColors.textDisabled,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Belum Absen', style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text(
                      'Anda belum melakukan absensi hari ini.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header row ────────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Absensi Hari Ini',
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                StatusBadge(status: attendance!.status),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),

            // ── Check-in row ──────────────────────────────────────────────
            _buildTimeRow(
              context,
              icon: Icons.login,
              label: 'Masuk',
              time: attendance!.checkInTime,
              color: AppColors.present,
            ),
            const SizedBox(height: 12),

            // ── Check-out row ─────────────────────────────────────────────
            _buildTimeRow(
              context,
              icon: Icons.logout,
              label: 'Keluar',
              time: attendance!.checkOutTime,
              color: AppColors.error,
            ),

            if (attendance!.workingMinutes != null) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.timer_outlined,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Total Kerja: ${_formatMinutes(attendance!.workingMinutes!)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTimeRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required DateTime? time,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            Text(
              time?.toTimeString ?? '—',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatMinutes(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return '${h}j ${m}m';
  }
}
