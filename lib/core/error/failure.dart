// ============================================================================
// FAILURE — representasi error lintas layer (Clean Architecture)
// ============================================================================

sealed class Failure {
  const Failure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => 'Failure($code): $message';
}

/// Gagal jaringan / server tidak dapat dihubungi.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Tidak ada koneksi internet.']);
}

/// Gagal dari sisi Appwrite (validasi, permission, dsb.).
class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}

/// Sesi tidak valid / kedaluwarsa — user perlu login ulang.
class SessionFailure extends Failure {
  const SessionFailure([super.message = 'Sesi berakhir, silakan masuk kembali.']);
}

/// Gagal autentikasi (email/password salah, akun belum aktif, dsb.).
class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code});
}

/// Gagal validasi input sebelum dikirim ke server.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Gagal upload media (Cloudinary).
class UploadFailure extends Failure {
  const UploadFailure([super.message = 'Gagal mengunggah berkas.']);
}

/// Error tak terduga.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Terjadi kesalahan tak terduga.']);
}
