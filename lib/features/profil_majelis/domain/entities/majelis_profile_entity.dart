// ============================================================================
// MAJELIS PROFILE ENTITY — domain layer
// ============================================================================

class MajelisProfile {
  final String id;
  final String title;
  final String description;
  final String address;
  final String phone;
  final String mapLink;
  final String imageUrl;

  const MajelisProfile({
    required this.id,
    required this.title,
    required this.description,
    required this.address,
    required this.phone,
    required this.mapLink,
    required this.imageUrl,
  });
}
