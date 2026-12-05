// ============================================================================
// IMPLEMENTASI REPOSITORY — profil majelis & struktur organisasi
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../../../beranda/data/data_sources/content_remote_data_source.dart';
import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/majelis_profile_entity.dart';
import '../../domain/repositories/majelis_profile_repository.dart';

class MajelisProfileRepositoryImpl implements MajelisProfileRepository {
  final ContentRemoteDataSource _remote;

  MajelisProfileRepositoryImpl(this._remote);

  @override
  Future<MajelisProfile?> getProfile() async {
    try {
      final row = await _remote.getFirstRow(AppConfig.colMajelisProfile);
      if (row == null) return null;
      return _fromRow(row);
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memuat profil majelis.',
        code: e.type,
      );
    }
  }

  @override
  Future<void> updateProfile({
    required String id,
    required String title,
    required String description,
    required String address,
    required String phone,
    required String mapLink,
    required String imageUrl,
  }) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      final data = <String, dynamic>{
        'title': title,
        'description': description,
        'address': address,
        'phone': phone,
        'map_link': mapLink,
        'image_url': imageUrl,
        'updated_at': now,
      };

      if (id.isEmpty) {
        await _remote.createRow(
          tableId: AppConfig.colMajelisProfile,
          rowId: ID.unique(),
          data: data,
        );
      } else {
        await _remote.updateRow(
          tableId: AppConfig.colMajelisProfile,
          rowId: id,
          data: data,
        );
      }
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memperbarui profil majelis.',
        code: e.type,
      );
    }
  }

  static MajelisProfile _fromRow(models.Row row) {
    final d = row.data;
    return MajelisProfile(
      id: row.$id,
      title: d['title'] as String? ?? '',
      description: d['description'] as String? ?? '',
      address: d['address'] as String? ?? '',
      phone: d['phone'] as String? ?? '',
      mapLink: d['map_link'] as String? ?? '',
      imageUrl: d['image_url'] as String? ?? '',
    );
  }
}
