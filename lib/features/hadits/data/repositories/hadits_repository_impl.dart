// ============================================================================
// HADITS REPOSITORY IMPLEMENTATION — data layer
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/dependency_type.dart';
import '../../../../core/services/orphan_protection_service.dart';
import '../../../../services/appwrite_service.dart';
import '../../domain/entities/hadits_entity.dart';

class HaditsRepositoryImpl {
  final TablesDB _tables;

  HaditsRepositoryImpl({TablesDB? tables})
      : _tables = tables ?? TablesDB(AppwriteService.client);

  /// Ambil daftar hadits dari Appwrite database.
  Future<List<HaditsItem>> getHaditsList({int limit = 100}) async {
    try {
      final result = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colHadits,
        queries: [Query.orderDesc('created_at'), Query.limit(limit)],
      );
      return result.rows.map(_fromRow).toList();
    } on AppwriteException catch (e) {
      // Jika koleksi belum ada/kosong di console, lemparkan ServerFailure
      throw ServerFailure(
        e.message ?? 'Gagal memuat pustaka hadits.',
        code: e.type,
      );
    }
  }

  /// Tambah hadits baru ke Appwrite.
  Future<HaditsItem> createHadits({
    required String arabic,
    required String translation,
    required String narrator,
    required String createdBy,
  }) async {
    try {
      final now = DateTime.now().toUtc();
      final row = await _tables.createRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colHadits,
        rowId: ID.unique(),
        data: {
          'arabic': arabic.trim(),
          'translation': translation.trim(),
          'narrator': narrator.trim(),
          'created_by': createdBy,
          'created_at': now.toIso8601String(),
        },
      );
      return _fromRow(row);
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menambahkan hadits.',
        code: e.type,
      );
    }
  }

  /// Hapus hadits dari Appwrite.
  Future<void> deleteHadits(String id) async {
    try {
      final counts = await OrphanProtectionService.getDependencyCountsByType(
        type: DependencyType.hadits,
        parentId: id,
      );
      if (counts.values.any((c) => c > 0)) {
        throw ServerFailure('Hadits masih memiliki data terhubung. Batalkan penghapusan.');
      }

      await _tables.deleteRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colHadits,
        rowId: id,
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menghapus hadits.',
        code: e.type,
      );
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Gagal menghapus hadits: $e');
    }
  }

  static HaditsItem _fromRow(models.Row row) {
    final d = row.data;
    return HaditsItem(
      id: row.$id,
      arabic: d['arabic'] as String? ?? '',
      translation: d['translation'] as String? ?? '',
      narrator: d['narrator'] as String? ?? '',
      createdBy: d['created_by'] as String? ?? '',
      createdAt: DateTime.tryParse(d['created_at'] as String? ?? '') ??
          DateTime.now().toUtc(),
    );
  }
}
