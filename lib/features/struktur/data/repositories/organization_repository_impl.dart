// ============================================================================
// IMPLEMENTASI REPOSITORY — struktur organisasi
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

  static OrganizationMember _fromRow(models.Row row) {
    final d = row.data;
    return OrganizationMember(
      name: d['name'] as String? ?? '',
      position: d['position'] as String? ?? '',
      photoUrl: d['photo_url'] as String? ?? '',
      period: d['period'] as String? ?? '',
      sortingOrder: (d['sorting_order'] as num?)?.toInt() ?? 0,
    );
  }
}
