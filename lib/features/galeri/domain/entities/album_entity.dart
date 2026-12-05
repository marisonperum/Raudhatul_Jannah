// ============================================================================
// ALBUM ITEM ENTITY — domain layer
// ============================================================================
class AlbumItem {
  final String id;
  final String title;
  final String description;
  final String coverUrl;
  final String createdBy;
  final DateTime? createdAt;

  const AlbumItem({
    required this.id,
    required this.title,
    required this.description,
    required this.coverUrl,
    required this.createdBy,
    this.createdAt,
  });
}
