// ============================================================================
// IMPLEMENTASI REPOSITORY — struktur organisasi (CRUD via Appwrite TablesDB)
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../../../beranda/data/data_sources/content_remote_data_source.dart';
import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/organization_member_entity.dart';
import '../../domain/repositories/organization_repository.dart';

class OrganizationRepositoryImpl implements OrganizationRepository {
  final ContentRemoteDataSource _remote;

  OrganizationRepositoryImpl(this._remote);

  @override
  Future<List<OrganizationMember>> getMembers() async {
    try {
      final result = await _remote.listRows(
        AppConfig.colOrganizationStructure,
        queries: [Query.orderAsc('sorting_order'), Query.limit(100)],
      );
      return result.rows.map(_fromRow).toList();
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memuat struktur organisasi.',
        code: e.type,
      );
    }
  }

  @override
  Future<OrganizationMember> createMember({
    required String name,
    required String position,
    required String category,
    String photoUrl = '',
    String period = '2025 - 2028',
    int sortingOrder = 10,
  }) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      final row = await _remote.createRow(
        tableId: AppConfig.colOrganizationStructure,
        rowId: ID.unique(),
        data: {
          'name': name,
          'position': position,
          'photo_url': photoUrl,
          'period': period,
          'sorting_order': sortingOrder,
          'created_at': now,
          'updated_at': now,
        },
      );
      return _fromRow(row);
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menambahkan anggota struktur.',
        code: e.type,
      );
    }
  }

  @override
  Future<OrganizationMember> updateMember(
    String id, {
    required String name,
    required String position,
    required String category,
    String photoUrl = '',
    String period = '2025 - 2028',
    int sortingOrder = 10,
  }) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      await _remote.updateRow(
        tableId: AppConfig.colOrganizationStructure,
        rowId: id,
        data: {
          'name': name,
          'position': position,
          'photo_url': photoUrl,
          'period': period,
          'sorting_order': sortingOrder,
          'updated_at': now,
        },
      );
      // Fetch or return updated entity
      return OrganizationMember(
        id: id,
        name: name,
        position: position,
        photoUrl: photoUrl,
        period: period,
        sortingOrder: sortingOrder,
        category: category,
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memperbarui anggota struktur.',
        code: e.type,
      );
    }
  }

  @override
  Future<void> deleteMember(String id) async {
    try {
      await _remote.deleteRow(
        tableId: AppConfig.colOrganizationStructure,
        rowId: id,
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal menghapus anggota struktur.',
        code: e.type,
      );
    }
  }

  static OrganizationMember _fromRow(models.Row row) {
    final d = row.data;
    final pos = d['position'] as String? ?? '';
    String cat = 'Inti';
    final p = pos.toLowerCase();
    if (p.contains('pembina') || p.contains('penasihat')) {
      cat = 'Pembina';
    } else if (p.contains('koordinator') || p.contains('bidang')) {
      cat = 'Bidang';
    }

    return OrganizationMember(
      id: row.$id,
      name: d['name'] as String? ?? '',
      position: pos,
      photoUrl: d['photo_url'] as String? ?? '',
      period: d['period'] as String? ?? '2025 - 2028',
      sortingOrder: (d['sorting_order'] as num?)?.toInt() ?? 10,
      category: cat,
    );
  }
}
