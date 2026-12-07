// ============================================================================
// IMPLEMENTASI REPOSITORY ALBUM — data layer (Appwrite TablesDB)
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/dependency_type.dart';
import '../../../../core/services/orphan_protection_service.dart';
import '../../../../services/appwrite_service.dart';
import '../../domain/entities/album_entity.dart';
import '../../domain/repositories/album_repository.dart';

class AlbumRepositoryImpl implements AlbumRepository {
  final TablesDB _tables;

  AlbumRepositoryImpl({TablesDB? tables})
      : _tables = tables ?? TablesDB(AppwriteService.client);

  @override
  Future<List<AlbumItem>> getAlbums() async {
    try {
      final result = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colAlbums,
        queries: [
          Query.orderDesc(r'$createdAt'),
          Query.limit(100),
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
        e.message ?? 'Gagal memuat daftar album.',
        code: e.type,
      );
    }
  }

  @override
  Future<AlbumItem> createAlbum({
    required String title,
    required String description,
    required String coverUrl,
    required String createdBy,
  }) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      final row = await _tables.createRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colAlbums,
        rowId: ID.unique(),
        data: {
          'title': title,
          'description': description,
          'cover_url': coverUrl,
          'created_by': createdBy,
          'created_at': now,
          'updated_at': now,
        },
      );
      return _fromRow(row);
    } on AppwriteException catch (e) {
      if (e.code == 404 ||
          (e.message?.contains('could not be found') ?? false) ||
          (e.type?.contains('not_found') ?? false)) {
        throw ServerFailure(
          'Tabel "${AppConfig.colAlbums}" belum dibuat di Appwrite Console. Silakan buat tabel "${AppConfig.colAlbums}" terlebih dahulu.',
          code: e.type,
        );
      }
      throw ServerFailure(
        e.message ?? 'Gagal membuat album.',
        code: e.type,
      );
    }
  }

  @override
  Future<AlbumItem> updateAlbum({
    required String id,
    required String title,
    required String description,
    required String coverUrl,
  }) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      final row = await _tables.updateRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colAlbums,
        rowId: id,
        data: {
          'title': title,
          'description': description,
          'cover_url': coverUrl,
          'updated_at': now,
        },
      );
      return _fromRow(row);
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memperbarui album.',
        code: e.type,
      );
    }
  }

  @override
  Future<void> deleteAlbum(String id) async {
    try {
      final counts = await OrphanProtectionService.getDependencyCountsByType(
        type: DependencyType.album,
        parentId: id,
      );
      final totalItems = counts['Foto Galeri'] ?? 0;
      if (totalItems > 0) {
        throw ServerFailure('Album masih memiliki foto/galeri terhubung ($totalItems item). Batalkan penghapusan.');
      }

      await _tables.deleteRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colAlbums,
        rowId: id,
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menghapus album.',
        code: e.type,
      );
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Gagal menghapus album: $e');
    }
  }

  static AlbumItem _fromRow(models.Row row) {
    final d = row.data;
    return AlbumItem(
      id: row.$id,
      title: (d['title'] ?? '').toString(),
      description: (d['description'] ?? '').toString(),
      coverUrl: (d['cover_url'] ?? '').toString(),
      createdBy: (d['created_by'] ?? '').toString(),
      createdAt: DateTime.tryParse(d['created_at'] ?? '') ??
          DateTime.tryParse(row.$createdAt),
    );
  }
}
