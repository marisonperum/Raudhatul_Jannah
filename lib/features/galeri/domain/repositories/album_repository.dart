import '../entities/album_entity.dart';

abstract class AlbumRepository {
  Future<List<AlbumItem>> getAlbums();
  Future<AlbumItem> createAlbum({
    required String title,
    required String description,
    required String coverUrl,
    required String createdBy,
  });
  Future<AlbumItem> updateAlbum({
    required String id,
    required String title,
    required String description,
    required String coverUrl,
  });
  Future<void> deleteAlbum(String id);
}
