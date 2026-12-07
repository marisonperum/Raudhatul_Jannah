// ============================================================================
// IMPLEMENTASI REPOSITORY INVENTARIS — data layer (CRUD via Appwrite TablesDB)
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/dependency_type.dart';
import '../../../../core/services/orphan_protection_service.dart';
import '../../../../services/appwrite_service.dart';
import '../../domain/entities/inventory_entity.dart';
import '../../domain/repositories/inventory_repository.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final TablesDB _tables;

  InventoryRepositoryImpl({TablesDB? tables})
      : _tables = tables ?? TablesDB(AppwriteService.client);

  @override
  Future<List<InventoryItem>> getItems() async {
    try {
      final rows = await _fetchAllPages(
        AppConfig.colInventaris,
        [Query.orderAsc('name')],
      );
      return rows.map(_fromRow).toList();
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memuat data inventaris.',
        code: e.type,
      );
    }
  }

  /// Mengambil semua baris lewat pagination offset (halaman 100, maksimum
  /// 1000 baris) agar daftar tidak terpotong batas 100 baris per permintaan.
  Future<List<models.Row>> _fetchAllPages(
    String tableId,
    List<String> baseQueries,
  ) async {
    const pageSize = 100;
    const maxRows = 1000;
    final all = <models.Row>[];
    while (all.length < maxRows) {
      final result = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: tableId,
        queries: [
          ...baseQueries,
          Query.limit(pageSize),
          Query.offset(all.length),
        ],
      );
      all.addAll(result.rows);
      if (result.rows.length < pageSize) break;
    }
    return all;
  }

  @override
  Future<InventoryItem> createItem({
    required String name,
    required String description,
    required int quantity,
    required String condition,
    required String location,
    DateTime? acquisitionDate,
    required String createdBy,
  }) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      // rowSecurity koleksi false — permission diatur level koleksi
      // (create/update: pengurus+ketua+super_admin), jadi tanpa permission row.
      final data = <String, dynamic>{
        'name': name,
        'description': description,
        'quantity': quantity,
        'condition': condition,
        'location': location,
        'image_url': '',
        'created_at': now,
        'updated_at': now,
        'created_by': createdBy,
      };
      if (acquisitionDate != null) {
        data['acquisition_date'] = acquisitionDate.toUtc().toIso8601String();
      }
      final row = await _tables.createRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colInventaris,
        rowId: ID.unique(),
        data: data,
      );
      return _fromRow(row);
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menyimpan data inventaris.',
        code: e.type,
      );
    }
  }

  @override
  Future<void> updateItem(
    String id, {
    required String name,
    required String description,
    required int quantity,
    required String condition,
    required String location,
    DateTime? acquisitionDate,
  }) async {
    try {
      final data = <String, dynamic>{
        'name': name,
        'description': description,
        'quantity': quantity,
        'condition': condition,
        'location': location,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };
      // Kolom datetime nullable: kirim null untuk menghapus nilai lama.
      data['acquisition_date'] =
          acquisitionDate?.toUtc().toIso8601String();
      await _tables.updateRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colInventaris,
        rowId: id,
        data: data,
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memperbarui data inventaris.',
        code: e.type,
      );
    }
  }

  @override
  Future<void> deleteItem(String id) async {
    try {
      final counts = await OrphanProtectionService.getDependencyCountsByType(
        type: DependencyType.inventory,
        parentId: id,
      );
      if (counts.values.any((c) => c > 0)) {
        throw ServerFailure('Inventaris masih memiliki data terhubung. Batalkan penghapusan.');
      }

      await _tables.deleteRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colInventaris,
        rowId: id,
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menghapus data inventaris.',
        code: e.type,
      );
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Gagal menghapus data inventaris: $e');
    }
  }

  static InventoryItem _fromRow(models.Row row) {
    final d = row.data;
    return InventoryItem(
      id: row.$id,
      name: d['name'] as String? ?? '',
      description: d['description'] as String? ?? '',
      quantity: (d['quantity'] as num?)?.toInt() ?? 0,
      condition: d['condition'] as String? ?? InventoryItem.conditionBaik,
      location: d['location'] as String? ?? '',
      acquisitionDate:
          DateTime.tryParse(d['acquisition_date'] as String? ?? ''),
      imageUrl: d['image_url'] as String? ?? '',
      createdBy: d['created_by'] as String? ?? '',
    );
  }
}
