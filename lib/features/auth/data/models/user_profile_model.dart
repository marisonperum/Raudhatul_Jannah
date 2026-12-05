// ============================================================================
// USER PROFILE MODEL — mapping row Appwrite ↔ entity
// ============================================================================
import '../../domain/entities/user_entity.dart';

class UserProfileModel {
  const UserProfileModel._();

  static UserEntity fromRow(String email, Map<dynamic, dynamic> data) {
    final subRole = data['sub_role'] as String?;
    return UserEntity(
      uid: data['user_id'] as String? ?? '',
      name: data['name'] as String? ?? '',
      email: email,
      address: data['address'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      role: _roleFromString(data['role'] as String?),
      // Flag kompatibilitas: baca kolom flag, fallback ke sub_role baru
      // agar peran turunan tetap berlaku bila flag belum disinkronkan.
      isBendahara:
          (data['is_bendahara'] as bool? ?? false) || subRole == 'bendahara',
      isSekretaris:
          (data['is_sekretaris'] as bool? ?? false) || subRole == 'sekretaris',
      status: _statusFromString(data['status'] as String?),
    );
  }

  static UserRole _roleFromString(String? value) {
    switch (value) {
      case 'pengurus':
        return UserRole.pengurus;
      case 'ketua':
        return UserRole.ketua;
      case 'super_admin':
        return UserRole.superAdmin;
      case 'jamaah':
      default:
        return UserRole.jamaah;
    }
  }

  static UserStatus _statusFromString(String? value) {
    switch (value) {
      case 'aktif':
        return UserStatus.aktif;
      case 'nonaktif':
        return UserStatus.nonaktif;
      case 'pending':
      default:
        return UserStatus.pending;
    }
  }
}
