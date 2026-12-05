// ============================================================================
// IMPLEMENTASI REPOSITORY JAMAAH — data layer (read-only via TablesDB)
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
          Query.equal('role', 'jamaah'),
          Query.orderDesc('created_at'),
          Query.limit(200),
        ],
      );
      return result.rows.map(_fromRow).toList();
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memuat daftar jamaah.',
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
    return JamaahMember(
      rowId: row.$id,
      userId: (d['user_id'] ?? '').toString(),
      name: (d['name'] ?? '').toString(),
      status: (d['status'] ?? 'pending').toString(),
      email: (d['email'] ?? '').toString(),
      phone: (d['phone'] ?? '').toString(),
      createdAt: parsedDate,
    );
  }
}
