// ============================================================================
// ORGANIZATION MEMBER ENTITY — domain layer
// ============================================================================

class OrganizationMember {
  final String name;
  final String position;
  final String photoUrl;
  final String period;
  final int sortingOrder;

  const OrganizationMember({
    required this.name,
    required this.position,
    required this.photoUrl,
    required this.period,
    required this.sortingOrder,
  });

  /// Kategori tampilan untuk chip filter (diturunkan dari jabatan).
  String get category {
    final p = position.toLowerCase();
    if (p.contains('pembina') || p.contains('penasihat')) return 'Pembina';
    if (p.contains('koordinator') || p.contains('bidang')) return 'Bidang';
    return 'Inti';
  }
}
