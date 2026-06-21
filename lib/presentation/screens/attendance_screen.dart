import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/themes/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/gps_validator.dart';
import '../providers/attendance_provider.dart';
import 'face_capture_screen.dart';

/// Attendance check-in / check-out screen.
///
/// Integrates GPSValidator boundary checking and FaceCaptureScreen verifications
/// before submitting attendance.
class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key, required this.employeeId});

  static const routeName = '/attendance';

  final String employeeId;

  void _showErrorDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.error,
          ),
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleCheckIn(
    BuildContext context,
    WidgetRef ref,
    AttendanceNotifier notifier,
  ) async {
    final gpsValidator = GPSValidator();

    // 1. Show a toast/loading feedback
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Memvalidasi lokasi GPS Anda...'),
        duration: Duration(seconds: 1),
      ),
    );

    // 2. Validate current GPS position
    final gpsResult = await gpsValidator.validateUserLocation();

    if (!context.mounted) return;

    if (gpsResult.status == 'SERVICE_DISABLED') {
      _showErrorDialog(
        context,
        'GPS Tidak Aktif',
        gpsResult.errorMessage ?? 'Silakan aktifkan layanan lokasi pada perangkat Anda.',
      );
      return;
    }

    if (gpsResult.status == 'PERMISSION_DENIED') {
      _showErrorDialog(
        context,
        'Izin Lokasi Ditolak',
        gpsResult.errorMessage ?? 'Silakan berikan izin akses lokasi untuk melakukan absensi.',
      );
      return;
    }

    if (gpsResult.status == 'OUTSIDE_AREA') {
      final distanceStr = gpsResult.distanceMeters != null
          ? '${gpsResult.distanceMeters!.toStringAsFixed(1)} m'
          : 'tak terhingga';
      _showErrorDialog(
        context,
        'Di Luar Radius Kantor',
        'Anda terdeteksi berada sejauh $distanceStr dari kantor. Jarak maksimal yang diperbolehkan adalah 500 m.',
      );
      return;
    }

    if (gpsResult.status == 'ERROR') {
      _showErrorDialog(
        context,
        'Kesalahan GPS',
        gpsResult.errorMessage ?? 'Gagal memvalidasi koordinat lokasi Anda.',
      );
      return;
    }

    // 3. Location is valid (IN_AREA) -> Prompt face verification
    ScaffoldMessenger.of(context).clearSnackBars();

    final capturedImagePath = await Navigator.of(context).pushNamed(
      FaceCaptureScreen.routeName,
    ) as String?;

    if (!context.mounted) return;

    if (capturedImagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verifikasi wajah dibatalkan.'),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // 4. Complete check-in using the location and captured selfie image
    final locationName = 'Pabrik (${gpsResult.distanceMeters?.toStringAsFixed(1)}m dari kantor)';
    await notifier.checkIn(
      location: locationName,
      photoUrl: capturedImagePath,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Absen Masuk Berhasil!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(attendanceProvider(employeeId));
    final notifier = ref.read(attendanceProvider(employeeId).notifier);
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: const Text('Absensi Karyawan')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Clock ───────────────────────────────────────────────────────
              Card(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 32,
                    horizontal: 24,
                  ),
                  child: Column(
                    children: [
                      Text(
                        now.toTimeString,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 52,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        now.toFullIndonesianDate,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // ── Location info ─────────────────────────────────
              const Row(
                children: [
                  Icon(Icons.my_location, color: AppColors.primary),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Validasi GPS & Verifikasi Wajah Wajib Aktif',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // ── Check In ───────────────────────────────────────────────────
              ElevatedButton.icon(
                onPressed: switch (state) {
                  AttendanceLoading() => null,
                  _ => () => _handleCheckIn(context, ref, notifier),
                },
                icon: const Icon(Icons.fingerprint),
                label: const Text('Absen Masuk'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.present,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 12),

              // ── Check Out ──────────────────────────────────────────────────
              OutlinedButton.icon(
                onPressed: switch (state) {
                  AttendanceLoaded(:final attendance)
                      when attendance != null && !attendance.hasCheckedOut =>
                    () => notifier.checkOut(
                          attendanceId: attendance.id,
                          location: 'Factory Main Gate',
                        ),
                  _ => null,
                },
                icon: const Icon(Icons.logout),
                label: const Text('Absen Keluar'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 24),

              // ── Loading / Error feedback ────────────────────────────────────
              if (state is AttendanceLoading)
                const Center(child: CircularProgressIndicator()),
              if (state is AttendanceError)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    state.failure.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
