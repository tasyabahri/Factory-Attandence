import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/themes/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/entities/employee_entity.dart';
import '../providers/attendance_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/attendance_card.dart';
import 'attendance_screen.dart';
import 'login_screen.dart';
import 'admin_screen.dart';

/// Main dashboard screen after login.
///
/// Shows a greeting, today's attendance status card, and a check-in/out CTA.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key, required this.employeeId});

  static const routeName = '/dashboard';

  final String employeeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final EmployeeEntity? employee = authState is Authenticated ? authState.employee : null;
    final activeEmployeeId = employee?.id ?? employeeId;

    final attendanceState = ref.watch(attendanceProvider(activeEmployeeId));
    final theme = Theme.of(context);

    // Listen for sign-out to return to login screen
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next is Unauthenticated) {
        Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          if (employee?.role == EmployeeRole.admin)
            IconButton(
              icon: const Icon(Icons.admin_panel_settings),
              tooltip: 'Admin Panel',
              onPressed: () => Navigator.of(context).pushNamed(AdminScreen.routeName),
            ),
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Keluar',
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async =>
            ref.read(attendanceProvider(activeEmployeeId).notifier).loadTodayAttendance(),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Greeting ────────────────────────────────────────────────────
            _buildGreeting(theme, employee),
            const SizedBox(height: 20),

            // ── Today's Date ─────────────────────────────────────────────────
            Text(
              DateTime.now().toFullIndonesianDate,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),

            // ── Attendance Status ─────────────────────────────────────────────
            _buildAttendanceSection(context, ref, attendanceState, activeEmployeeId),
            const SizedBox(height: 24),

            // ── Quick Stats ───────────────────────────────────────────────────
            _buildQuickStats(theme),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed(
          AttendanceScreen.routeName,
          arguments: activeEmployeeId,
        ),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.textPrimary,
        icon: const Icon(Icons.fingerprint),
        label: const Text(
          'Absen Sekarang',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _buildGreeting(ThemeData theme, EmployeeEntity? employee) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Selamat Pagi 🌤️'
        : hour < 15
            ? 'Selamat Siang ☀️'
            : hour < 18
                ? 'Selamat Sore 🌇'
                : 'Selamat Malam 🌙';

    final name = employee?.fullName ?? 'Karyawan';
    final role = employee?.role.name.toUpperCase() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(greeting, style: theme.textTheme.bodyMedium),
            if (role.isNotEmpty) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  role,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Text(
          name,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'ID: ${employee?.employeeNumber ?? '-'}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildAttendanceSection(
    BuildContext context,
    WidgetRef ref,
    AttendanceState state,
    String activeEmployeeId,
  ) {
    return switch (state) {
      AttendanceInitial() => ElevatedButton.icon(
          onPressed: () => ref
              .read(attendanceProvider(activeEmployeeId).notifier)
              .loadTodayAttendance(),
          icon: const Icon(Icons.refresh),
          label: const Text('Muat Data Absensi'),
        ),
      AttendanceLoading() => const Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: CircularProgressIndicator(),
          ),
        ),
      AttendanceLoaded(:final attendance) => attendance != null
          ? AttendanceCard(attendance: attendance)
          : const AttendanceCard(attendance: null),
      AttendanceError(:final failure) => Card(
          color: AppColors.error.withOpacity(0.1),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: AppColors.error),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    failure.message,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
              ],
            ),
          ),
        ),
    };
  }

  Widget _buildQuickStats(ThemeData theme) {
    // Placeholder stats cards – replace with real data from a provider
    final stats = [
      ('Hadir', '18', AppColors.present),
      ('Terlambat', '2', AppColors.late),
      ('Izin', '1', AppColors.leave),
      ('Absen', '0', AppColors.absent),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ringkasan Bulan Ini', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.2,
          children: stats
              .map(
                (s) => Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: s.$3.withOpacity(0.15),
                          child: Text(
                            s.$2,
                            style: TextStyle(
                              color: s.$3,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(s.$1, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
