// ============================================================================
// IMPLEMENTASI REPOSITORY GALERI — data layer (Appwrite TablesDB + Cloudinary)
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../services/appwrite_service.dart';
import '../../domain/entities/gallery_entity.dart';
import '../../domain/repositories/gallery_repository.dart';

class GalleryRepositoryImpl implements GalleryRepository {
  final TablesDB _tables;

  GalleryRepositoryImpl({TablesDB? tables})
      : _tables = tables ?? TablesDB(AppwriteService.client);

  @override
  Future<List<GalleryItem>> getGalleryByAlbum(String albumId) async {
    try {
      final result = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colGalleries,
        queries: [
          Query.equal('album_id', albumId),
          Query.orderDesc(r'$createdAt'),
          Query.limit(200),
        ],
      );
      return result.rows.map(_fromRow).toList();
    } on AppwriteException catch (e) {
      if (e.code == 404 ||
          (e.message?.contains('could not be found') ?? false) ||
          (e.type?.contains('not_found') ?? false)) {
        return [];
      }
      throw ServerFailure(
        e.message ?? 'Gagal memuat foto dalam album.',
        code: e.type,
      );
    }
  }

  @override
  Future<GalleryItem> createGalleryItem({
    required String albumId,
    required String title,
    required String imageUrl,
    required String uploadedBy,
    required String createdBy,
    String category = 'lainnya',
  }) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      final row = await _tables.createRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colGalleries,
        rowId: ID.unique(),
        data: {
          'album_id': albumId,
          'title': title,
          'image_url': imageUrl,
          'category': category,
          'uploaded_by': uploadedBy,
          'created_at': now,
          'updated_at': now,
          'created_by': createdBy,
        },
      );
      return _fromRow(row);
    } on AppwriteException catch (e) {
      if (e.code == 404 ||
          (e.message?.contains('could not be found') ?? false) ||
          (e.type?.contains('not_found') ?? false)) {
        throw ServerFailure(
          'Tabel "${AppConfig.colGalleries}" belum dibuat di Appwrite Console. Silakan buat tabel "${AppConfig.colGalleries}" terlebih dahulu.',
          code: e.type,
        );
      }
      throw ServerFailure(
        e.message ?? 'Gagal menyimpan foto galeri.',
        code: e.type,
      );
    }
  }

  @override
  Future<void> deleteGalleryItem(String id) async {
    try {
      await _tables.deleteRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colGalleries,
        rowId: id,
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menghapus foto galeri.',
        code: e.type,
      );
    }
  }

  static GalleryItem _fromRow(models.Row row) {
    final d = row.data;
    return GalleryItem(
      id: row.$id,
      albumId: (d['album_id'] ?? '').toString(),
      title: (d['title'] ?? '').toString(),
      imageUrl: (d['image_url'] ?? '').toString(),
      uploadedBy: (d['uploaded_by'] ?? '').toString(),
      createdBy: (d['created_by'] ?? '').toString(),
    );
  }
}
