// ============================================================================
// JAMAAH MEMBER ENTITY — SDM & Struktur Organisasi Domain Model
// ============================================================================

class JamaahMember {
  final String rowId;
  final String userId;
  final String name;
  final String status; // pending | aktif | nonaktif
  final String role; // ketua | wakil_ketua | sekretaris | bendahara | imam | muadzin | pengurus | jamaah | super_admin
  final String? subRole; // bendahara | sekretaris | pembina_penasehat | pelaksana_teknis | null
  final bool isBendahara;
  final bool isSekretaris;
  final bool isHidden;
  final String position; // Jabatan spesifik (cth: "Ketua Majelis", "Koordinator Bidang Sosial")
  final String email;
  final String phone;
  final String address;
  final DateTime? createdAt;

  const JamaahMember({
    required this.rowId,
    required this.userId,
    required this.name,
    required this.status,
    this.role = 'jamaah',
    this.subRole,
    this.isBendahara = false,
    this.isSekretaris = false,
    this.isHidden = false,
    this.position = '',
    String? email,
    String? phone,
    String? address,
    this.createdAt,
  })  : email = email ?? '',
        phone = phone ?? '',
        address = address ?? '';

  bool get isAktif => status == 'aktif' && !isHidden;
  bool get isPending => status == 'pending' && !isHidden;
  bool get isNonaktif => status == 'nonaktif' || isHidden;

  String get displayEmail => email.trim().isEmpty ? '-' : email;
  String get displayPhone => phone.trim().isEmpty ? '-' : phone;
  String get displayAddress => address.trim().isEmpty ? '-' : address;

  String get statusLabel {
    if (isHidden) return 'Hidden';
    switch (status) {
      case 'aktif':
        return 'Aktif';
      case 'nonaktif':
        return 'Nonaktif';
      default:
        return 'Pending';
    }
  }

  /// Rangking hierarki untuk pengurutan SDM cerdas (Smart Sorting)
  int get hierarchyRank {
    final r = role.toLowerCase().replaceAll(' ', '_').replaceAll('-', '_');
    final s = (subRole ?? '').toLowerCase().replaceAll(' ', '_').replaceAll('-', '_');
    final p = position.toLowerCase();

    if ((r.contains('ketua') && !r.contains('wakil')) || p.contains('ketua majelis')) return 1;
    if (r.contains('wakil') || p.contains('wakil ketua')) return 2;
    if (r.contains('sekretaris') || s.contains('sekretaris') || isSekretaris || p.contains('sekretaris')) return 3;
    if (r.contains('bendahara') || s.contains('bendahara') || isBendahara || p.contains('bendahara')) return 4;
    if (r.contains('imam') || p.contains('imam')) return 5;
    if (r.contains('muadzin') || p.contains('muadzin')) return 6;
    if (r.contains('koordinator') || s.contains('pelaksana') || s.contains('pembina') || p.contains('koordinator') || p.contains('bidang')) return 7;
    if (r.contains('pengurus') || r.contains('superadmin') || r.contains('super_admin') || r.contains('admin') || p.contains('pengurus')) return 8;
    return 9; // Jamaah
  }

  /// Label Jabatan Publik
  String get displayPosition {
    if (position.trim().isNotEmpty) return position;
    if (isBendahara || subRole == 'bendahara') return 'Bendahara Majelis';
    if (isSekretaris || subRole == 'sekretaris') return 'Sekretaris Majelis';
    if (subRole == 'pembina_penasehat') return 'Pembina & Penasehat';
    if (subRole == 'pelaksana_teknis') return 'Pelaksana Teknis';
    switch (role.toLowerCase()) {
      case 'ketua':
        return 'Ketua Majelis';
      case 'superadmin':
      case 'super_admin':
        return 'Super Admin Majelis';
      case 'wakil_ketua':
        return 'Wakil Ketua';
      case 'sekretaris':
        return 'Sekretaris Majelis';
      case 'bendahara':
        return 'Bendahara Majelis';
      case 'imam':
        return 'Imam Majelis';
      case 'muadzin':
        return 'Muadzin Majelis';
      case 'pengurus':
      case 'admin':
        return 'Pengurus Majelis';
      default:
        return 'Jamaah Majelis';
    }
  }

  /// Badge tag jabatan singkat
  String get badgeTag {
    switch (hierarchyRank) {
      case 1:
        return 'KETUA MAJELIS';
      case 2:
        return 'WAKIL KETUA';
      case 3:
        return 'SEKRETARIS';
      case 4:
        return 'BENDAHARA';
      case 5:
        return 'IMAM';
      case 6:
        return 'MUADZIN';
      case 7:
        return 'KOORDINATOR';
      case 8:
        return role == 'super_admin' ? 'SUPER ADMIN' : 'PENGURUS';
      default:
        return 'JAMAAH';
    }
  }

  bool get isLeader => hierarchyRank == 1;
  bool get isCoreExecutive => hierarchyRank >= 2 && hierarchyRank <= 5;
  bool get isExecutive => hierarchyRank >= 1 && hierarchyRank <= 8;
}
