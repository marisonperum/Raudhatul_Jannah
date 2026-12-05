// ============================================================================
// GALLERY ITEM ENTITY — domain layer
// ============================================================================
class GalleryItem {
  final String id;
  final String albumId;
  final String title;
  final String imageUrl; // publicId Cloudinary atau URL penuh
  final String uploadedBy;
  final String createdBy;

  const GalleryItem({
    required this.id,
    required this.albumId,
    required this.title,
    required this.imageUrl,
    required this.uploadedBy,
    required this.createdBy,
  });
}
