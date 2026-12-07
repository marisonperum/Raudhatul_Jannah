// ============================================================================
// ORGANIZATION MEMBER ENTITY — domain layer
// ============================================================================

class OrganizationMember {
  final String id;
  final String name;
  final String position;
  final String photoUrl;
  final String period;
  final int sortingOrder;
  final String category;

  const OrganizationMember({
    required this.id,
    required this.name,
    required this.position,
    required this.photoUrl,
    required this.period,
    required this.sortingOrder,
    required this.category,
  });
}
