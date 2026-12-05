// ============================================================================
// AUTH REPOSITORY — kontrak domain layer
// ============================================================================
import '../entities/user_entity.dart';

abstract class AuthRepository {
  /// Registrasi terbuka: buat akun + profil jamaah berstatus `pending`.
  Future<UserEntity> register({
    required String name,
    required String email,
    required String password,
    required String address,
    required String phone,
  });

  /// Login email + password; mengembalikan profil user.
  Future<UserEntity> login({
    required String email,
    required String password,
  });

  /// Pulihkan sesi saat aplikasi dibuka. Null bila belum login.
  Future<UserEntity?> restoreSession();

  /// Ambil ulang profil (untuk cek status persetujuan).
  Future<UserEntity> reloadProfile();

  /// Simpan token FCM perangkat ke profil user.
  Future<void> saveFcmToken(String token);

  /// Akhiri sesi.
  Future<void> logout();
}
