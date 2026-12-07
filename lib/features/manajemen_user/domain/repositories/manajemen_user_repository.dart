// ============================================================================
// USER MANAGEMENT REPOSITORY — kontrak domain layer
// ============================================================================
import '../entities/user_profile_item.dart';

abstract class ManajemenUserRepository {
  /// Daftar seluruh profil user (hanya Super Admin, via permission tim).
  Future<List<UserProfileItem>> listUsers();

  /// Ubah peran user (server-side via Appwrite Function `manage-user`).
  /// [subRole] hanya dipakai bila [role] == 'pengurus':
  /// bendahara | sekretaris | pembina_penasehat | pelaksana_teknis | null.
  Future<void> setRole({
    required String userId,
    required String role,
    String? subRole,
  });

  /// Ubah status user: 'aktif' | 'nonaktif' (setujui/tolak pendaftaran).
  Future<void> setStatus({required String userId, required String status});

  /// Set status soft delete / hidden (is_hidden = true/false).
  Future<void> setHiddenStatus({required String userId, required bool isHidden});
}
