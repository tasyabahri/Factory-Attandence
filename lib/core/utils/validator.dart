/// Stateless input validation helpers for form fields.
///
/// Each method returns an error message [String] when validation fails,
/// or `null` when the value is valid — matching Flutter's [FormField.validator]
/// signature for direct use in [TextFormField].
abstract final class AppValidator {
  // ── Employee ID ────────────────────────────────────────────────────────────

  /// Validates an employee ID (non-empty, alphanumeric, 4–10 chars).
  static String? employeeId(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'ID karyawan tidak boleh kosong.';
    }
    final trimmed = value.trim();
    if (trimmed.length < 3 || trimmed.length > 20) {
      return 'ID karyawan harus terdiri dari 3 hingga 20 karakter.';
    }
    if (!RegExp(r'^[a-zA-Z0-9\-]+$').hasMatch(trimmed)) {
      return 'ID karyawan hanya boleh berisi huruf, angka, dan tanda hubung.';
    }
    return null;
  }

  // ── Password ───────────────────────────────────────────────────────────────

  /// Validates a password (min 6 chars).
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi tidak boleh kosong.';
    }
    if (value.length < 6) {
      return 'Kata sandi minimal 6 karakter.';
    }
    return null;
  }

  // ── General Text ───────────────────────────────────────────────────────────

  /// Validates a required text field.
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'Field'} tidak boleh kosong.';
    }
    return null;
  }

  // ── Phone ──────────────────────────────────────────────────────────────────

  /// Validates a basic Indonesian phone number format.
  static String? phoneNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nomor telepon tidak boleh kosong.';
    }
    final trimmed = value.trim().replaceAll(' ', '');
    if (!RegExp(r'^(\+62|62|0)[0-9]{8,12}$').hasMatch(trimmed)) {
      return 'Format nomor telepon tidak valid.';
    }
    return null;
  }

  // ── Geolocation ────────────────────────────────────────────────────────────

  /// Validates that [distanceMeters] is within [maxRadius].
  static String? withinGeofence(double distanceMeters, double maxRadius) {
    if (distanceMeters > maxRadius) {
      return 'Lokasi Anda berada di luar area pabrik '
          '(${distanceMeters.toStringAsFixed(0)} m dari pusat).';
    }
    return null;
  }
}
