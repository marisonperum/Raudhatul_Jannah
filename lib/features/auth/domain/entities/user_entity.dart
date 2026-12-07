// ============================================================================
// USER ENTITY — domain layer
// ============================================================================

enum UserRole { jamaah, pengurus, ketua, superAdmin }

enum UserStatus { pending, aktif, nonaktif }

class UserEntity {
  final String uid;
  final String name;
  final String email;
  final String address;
  final String phone;
  final String photoUrl;
  final UserRole role;
  final bool isBendahara;
  final bool isSekretaris;
  final UserStatus status;
  final DateTime? createdAt;

  const UserEntity({
    required this.uid,
    required this.name,
    required this.email,
    this.address = '',
    this.phone = '',
    this.photoUrl = '',
    required this.role,
    required this.isBendahara,
    required this.isSekretaris,
    required this.status,
    this.createdAt,
  });

  bool get isActive => status == UserStatus.aktif;
  bool get isPending => status == UserStatus.pending;

  /// Role tampilan (mencakup sub-role Bendahara/Sekretaris) untuk menu layanan.
  String get displayRole {
    if (role == UserRole.pengurus && isBendahara) return 'Bendahara';
    if (role == UserRole.pengurus && isSekretaris) return 'Sekretaris';
    switch (role) {
      case UserRole.jamaah:
        return 'Jamaah';
      case UserRole.pengurus:
        return 'Pengurus';
      case UserRole.ketua:
        return 'Ketua';
      case UserRole.superAdmin:
        return 'Super Admin';
    }
  }
}
