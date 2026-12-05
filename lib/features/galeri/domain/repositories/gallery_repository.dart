import '../entities/gallery_entity.dart';

abstract class GalleryRepository {
  Future<List<GalleryItem>> getGalleryByAlbum(String albumId);
  Future<GalleryItem> createGalleryItem({
    required String albumId,
    required String title,
    required String imageUrl,
    required String uploadedBy,
    required String createdBy,
    String category = 'lainnya',
  });
  Future<void> deleteGalleryItem(String id);
}
