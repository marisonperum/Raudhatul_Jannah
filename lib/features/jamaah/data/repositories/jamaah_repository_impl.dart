// ============================================================================
// IMPLEMENTASI REPOSITORY JAMAAH & SDM — data layer (TablesDB)
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../services/appwrite_service.dart';
import '../../domain/entities/jamaah_member_entity.dart';
import '../../domain/repositories/jamaah_repository.dart';

class JamaahRepositoryImpl implements JamaahRepository {
  final TablesDB _tables;

  JamaahRepositoryImpl({TablesDB? tables})
      : _tables = tables ?? TablesDB(AppwriteService.client);

  @override
  Future<List<JamaahMember>> listJamaah() async {
    try {
      final result = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colUserProfiles,
        queries: [
          Query.orderDesc('created_at'),
          Query.limit(500),
        ],
      );
      final members = result.rows.map(_fromRow).toList();
      // Smart Sorting berdasarkan rangking hierarki jabatan SDM
      members.sort((a, b) => a.hierarchyRank.compareTo(b.hierarchyRank));
      return members;
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memuat daftar SDM majelis.',
        code: e.type,
      );
    }
  }

  static JamaahMember _fromRow(models.Row row) {
    final d = row.data;
    final createdAtRaw = d['created_at'] ?? row.$createdAt;
    DateTime? parsedDate;
    if (createdAtRaw is String) {
      parsedDate = DateTime.tryParse(createdAtRaw);
    }

    final roleStr = (d['role'] ?? d['user_role'] ?? 'jamaah').toString();
    final subRoleStr = d['sub_role'] as String?;
    final isBendahara = (d['is_bendahara'] as bool? ?? false) || subRoleStr == 'bendahara';
    final isSekretaris = (d['is_sekretaris'] as bool? ?? false) || subRoleStr == 'sekretaris';
    final isHidden = d['is_hidden'] as bool? ?? false;
    final positionStr = (d['position'] ?? d['jabatan'] ?? '').toString();

    return JamaahMember(
      rowId: row.$id,
      userId: (d['user_id'] ?? '').toString(),
      name: (d['name'] ?? '').toString(),
      status: (d['status'] ?? 'aktif').toString(),
      role: roleStr,
      subRole: subRoleStr,
      isBendahara: isBendahara,
      isSekretaris: isSekretaris,
      isHidden: isHidden,
      position: positionStr,
      email: (d['email'] ?? '').toString(),
      phone: (d['phone'] ?? '').toString(),
      address: (d['address'] ?? '').toString(),
      createdAt: parsedDate,
    );
  }
}
