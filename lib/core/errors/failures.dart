import 'package:equatable/equatable.dart';

/// Base class for all domain-level failures.
///
/// Failures represent expected error conditions that the presentation layer
/// needs to handle gracefully (e.g. show an error message to the user).
/// They are distinct from [Exception] – they are *value objects*, not control flow.
abstract class Failure extends Equatable {
  const Failure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() => '$runtimeType(message: $message)';
}

// ── Network / Server Failures ─────────────────────────────────────────────────

/// The device has no internet connection.
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'Tidak ada koneksi internet. Periksa jaringan Anda.',
  });
}

/// Firestore / server returned an unexpected error.
class ServerFailure extends Failure {
  const ServerFailure({super.message = 'Terjadi kesalahan pada server.'});
}

// ── Auth Failures ─────────────────────────────────────────────────────────────

/// The user is not authenticated or the session has expired.
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    super.message = 'Sesi telah berakhir. Silakan masuk kembali.',
  });
}

/// The provided credentials are invalid.
class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure({
    super.message = 'ID atau kata sandi salah.',
  });
}

// ── Data Failures ─────────────────────────────────────────────────────────────

/// The requested document was not found in Firestore.
class NotFoundFailure extends Failure {
  const NotFoundFailure({String? message})
    : super(message: message ?? 'Data tidak ditemukan.');
}

/// Serialization or deserialization of data failed.
class ParseFailure extends Failure {
  const ParseFailure({super.message = 'Gagal membaca data dari server.'});
}

// ── Attendance-specific Failures ──────────────────────────────────────────────

/// The employee has already checked in today.
class AlreadyCheckedInFailure extends Failure {
  const AlreadyCheckedInFailure({
    super.message = 'Anda sudah melakukan absen masuk hari ini.',
  });
}

/// The employee has not checked in yet, so check-out is impossible.
class NotCheckedInFailure extends Failure {
  const NotCheckedInFailure({
    super.message = 'Anda belum melakukan absen masuk.',
  });
}

/// The location is outside the allowed geofence radius.
class OutOfRangeFailure extends Failure {
  const OutOfRangeFailure({
    super.message = 'Lokasi Anda berada di luar area pabrik.',
  });
}

/// A catch-all failure for unhandled errors.
class UnknownFailure extends Failure {
  const UnknownFailure({super.message = 'Terjadi kesalahan yang tidak diketahui.'});
}
