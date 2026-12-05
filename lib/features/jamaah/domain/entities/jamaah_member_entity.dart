// ============================================================================
// JAMAAH MEMBER ENTITY — domain layer
// ============================================================================

class JamaahMember {
  final String rowId;
  final String userId;
  final String name;
  final String status; // pending | aktif | nonaktif
  final String email;
  final String phone;
  final DateTime? createdAt;

  const JamaahMember({
    required this.rowId,
    required this.userId,
    required this.name,
    required this.status,
    String? email,
    String? phone,
    this.createdAt,
  })  : email = email ?? '',
        phone = phone ?? '';

  bool get isAktif => status == 'aktif';
  bool get isPending => status == 'pending';
  bool get isNonaktif => status == 'nonaktif';

  String get displayEmail => email.trim().isEmpty ? '-' : email;
  String get displayPhone => phone.trim().isEmpty ? '-' : phone;

  String get statusLabel {
    switch (status) {
      case 'aktif':
        return 'Aktif';
      case 'nonaktif':
        return 'Nonaktif';
      default:
        return 'Pending';
    }
  }
}
