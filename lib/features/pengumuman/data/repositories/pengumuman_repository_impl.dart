// ============================================================================
// IMPLEMENTASI REPOSITORY PENGUMUMAN — data layer (CRUD via Appwrite TablesDB)
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../services/appwrite_service.dart';
import '../../domain/entities/pengumuman_entity.dart';
import '../../domain/repositories/pengumuman_repository.dart';

class PengumumanRepositoryImpl implements PengumumanRepository {
  final TablesDB _tables;

  PengumumanRepositoryImpl({TablesDB? tables})
      : _tables = tables ?? TablesDB(AppwriteService.client);

  @override
  Future<List<PengumumanItem>> getAnnouncements({int limit = 50}) async {
    try {
      final result = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colAnnouncements,
        queries: [Query.orderDesc('publish_date'), Query.limit(limit)],
      );
      return result.rows.map(_fromRow).toList();
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memuat pengumuman.',
        code: e.type,
      );
    }
  }

  @override
  Future<PengumumanItem> createAnnouncement({
    required String title,
    required String content,
    required String createdBy,
    bool isUndangan = false,
    String? targetBlok,
  }) async {
    final now = DateTime.now().toUtc().toIso8601String();
    final fullData = {
      'title': title,
      'content': content,
      'attachment_url': '',
      'publish_date': now,
      'created_at': now,
      'updated_at': now,
      'created_by': createdBy,
      'is_undangan': isUndangan,
      'target_blok': targetBlok ?? 'Semua Blok',
    };

    try {
      final row = await _tables.createRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colAnnouncements,
        rowId: ID.unique(),
        data: fullData,
      );
      return _fromRow(row);
    } on AppwriteException catch (_) {
      // Jika Appwrite Console belum memiliki skema is_undangan / target_blok,
      // fallback otomatis ke payload standar agar pengumuman tetap tersimpan dengan sukses.
      try {
        final fallbackData = {
          'title': title,
          'content': content,
          'attachment_url': '',
          'publish_date': now,
          'created_at': now,
          'updated_at': now,
          'created_by': createdBy,
        };
        final row = await _tables.createRow(
          databaseId: AppConfig.appwriteDatabaseId,
          tableId: AppConfig.colAnnouncements,
          rowId: ID.unique(),
          data: fallbackData,
        );
        return _fromRow(row);
      } on AppwriteException catch (e2) {
        throw ServerFailure(
          e2.message ?? 'Gagal menyimpan pengumuman.',
          code: e2.type,
        );
      }
    }
  }

  @override
  Future<void> updateAnnouncement(
    String id, {
    required String title,
    required String content,
    bool isUndangan = false,
    String? targetBlok,
  }) async {
    final fullData = {
      'title': title,
      'content': content,
      'is_undangan': isUndangan,
      'target_blok': targetBlok ?? 'Semua Blok',
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    try {
      await _tables.updateRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colAnnouncements,
        rowId: id,
        data: fullData,
      );
    } on AppwriteException catch (_) {
      try {
        final fallbackData = {
          'title': title,
          'content': content,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        };
        await _tables.updateRow(
          databaseId: AppConfig.appwriteDatabaseId,
          tableId: AppConfig.colAnnouncements,
          rowId: id,
          data: fallbackData,
        );
        return;
      } on AppwriteException catch (e2) {
        throw ServerFailure(
          e2.message ?? 'Gagal memperbarui pengumuman.',
          code: e2.type,
        );
      }
    }
  }

  @override
  Future<void> deleteAnnouncement(String id) async {
    try {
      await _tables.deleteRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colAnnouncements,
        rowId: id,
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menghapus pengumuman.',
        code: e.type,
      );
    }
  }

  static PengumumanItem _fromRow(models.Row row) {
    final d = row.data;
    return PengumumanItem(
      id: row.$id,
      title: d['title'] as String? ?? '',
      content: d['content'] as String? ?? '',
      attachmentUrl: d['attachment_url'] as String? ?? '',
      publishDate: DateTime.tryParse(d['publish_date'] as String? ?? '') ??
          DateTime.now().toUtc(),
      isUndangan: d['is_undangan'] as bool? ?? false,
      targetBlok: d['target_blok'] as String? ?? 'Semua Blok',
    );
  }
}
