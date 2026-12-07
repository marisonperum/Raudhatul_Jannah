// ============================================================================
// USER MANAGEMENT ENTITY — domain layer
// ============================================================================
class UserProfileItem {
  final String rowId;
  final String userId;
  final String name;
  final String role; // jamaah | pengurus | ketua | super_admin

  /// Sub-peran tim pengurus:
  /// bendahara | sekretaris | pembina_penasehat | pelaksana_teknis | null.
  final String? subRole;

  // Flag kompatibilitas (diturunkan dari subRole saat data baru disimpan).
  final bool isBendahara;
  final bool isSekretaris;
  final bool isHidden;
  final String status; // pending | aktif | nonaktif

  const UserProfileItem({
    required this.rowId,
    required this.userId,
    required this.name,
    required this.role,
    this.subRole,
    required this.isBendahara,
    required this.isSekretaris,
    this.isHidden = false,
    required this.status,
  });

  bool get isPending => status == 'pending' && !isHidden;
  bool get isAktif => status == 'aktif' && !isHidden;
  bool get isNonaktif => status == 'nonaktif' || isHidden;

  String get roleLabel {
    switch (role) {
      case 'super_admin':
        return 'Super Admin';
      case 'ketua':
        return 'Ketua';
      case 'pengurus':
        if (subRoleLabel != null) return subRoleLabel!;
        if (isBendahara) return 'Bendahara';
        if (isSekretaris) return 'Sekretaris';
        return 'Pengurus';
      default:
        return 'Jamaah';
    }
  }

  /// Label sub-peran pengurus, null bila bukan pengurus / tanpa jabatan.
  String? get subRoleLabel {
    switch (subRole) {
      case 'bendahara':
        return 'Bendahara';
      case 'sekretaris':
        return 'Sekretaris';
      case 'pembina_penasehat':
        return 'Pembina & Penasehat';
      case 'pelaksana_teknis':
        return 'Pelaksana Teknis';
      default:
        return null;
    }
  }

  String get statusLabel {
    if (isHidden) return 'Hidden';
    switch (status) {
      case 'aktif':
        return 'Aktif';
      case 'nonaktif':
        return 'Nonaktif';
      default:
        return 'Menunggu';
    }
  }

  /// Nilai peran mentah yang dipilih di dropdown ubah peran.
  String get roleValue {
    if (role == 'pengurus' && isBendahara) return 'bendahara';
    if (role == 'pengurus' && isSekretaris) return 'sekretaris';
    return role;
  }

  /// Pilihan sub-peran pengurus di dialog ubah peran.
  static const List<(String?, String)> pengurusSubRoles = [
    (null, 'Tanpa Jabatan'),
    ('bendahara', 'Bendahara'),
    ('sekretaris', 'Sekretaris'),
    ('pembina_penasehat', 'Pembina & Penasehat'),
    ('pelaksana_teknis', 'Pelaksana Teknis'),
  ];

  /// Konversi (role, subRole) ke flag kompatibilitas bendahara/sekretaris.
  static (bool, bool) flagsFor(String? subRole) =>
      (subRole == 'bendahara', subRole == 'sekretaris');
}
