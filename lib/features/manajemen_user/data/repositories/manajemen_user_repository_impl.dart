// ============================================================================
// IMPLEMENTASI REPOSITORY MANAJEMEN USER — data layer
// (list via TablesDB; mutasi via Appwrite Function `manage-user` + TablesDB fallback)
// ============================================================================
import 'dart:convert';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart' as enums;
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../services/appwrite_service.dart';
import '../../domain/entities/user_profile_item.dart';
import '../../domain/repositories/manajemen_user_repository.dart';

class ManajemenUserRepositoryImpl implements ManajemenUserRepository {
  final TablesDB _tables;
  final Functions _functions;

  ManajemenUserRepositoryImpl({TablesDB? tables, Functions? functions})
      : _tables = tables ?? TablesDB(AppwriteService.client),
        _functions = functions ?? Functions(AppwriteService.client);

  @override
  Future<List<UserProfileItem>> listUsers() async {
    try {
      final result = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colUserProfiles,
        queries: [Query.orderAsc('name'), Query.limit(100)],
      );
      return result.rows.map(_fromRow).toList();
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memuat daftar user.',
        code: e.type,
      );
    }
  }

  @override
  Future<void> setRole({
    required String userId,
    required String role,
    String? subRole,
  }) async {
    try {
      await _execute({
        'action': 'set-role',
        'userId': userId,
        'role': role,
        'subRole': subRole,
      });
    } catch (_) {
      // Fallback langsung ke database jika Function Appwrite belum/gagal merespons
      final (isBendahara, isSekretaris) = UserProfileItem.flagsFor(subRole);
      final rows = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colUserProfiles,
        queries: [Query.equal('user_id', userId), Query.limit(1)],
      );
      if (rows.rows.isNotEmpty) {
        await _tables.updateRow(
          databaseId: AppConfig.appwriteDatabaseId,
          tableId: AppConfig.colUserProfiles,
          rowId: rows.rows.first.$id,
          data: {
            'role': role,
            'sub_role': subRole ?? '',
            'is_bendahara': isBendahara,
            'is_sekretaris': isSekretaris,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          },
        );
      }
    }
  }

  @override
  Future<void> setStatus({required String userId, required String status}) async {
    try {
      await _execute({
        'action': 'set-status',
        'userId': userId,
        'status': status,
      });
    } catch (_) {
      // Fallback langsung ke database jika Function Appwrite belum/gagal merespons
      final rows = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colUserProfiles,
        queries: [Query.equal('user_id', userId), Query.limit(1)],
      );
      if (rows.rows.isNotEmpty) {
        await _tables.updateRow(
          databaseId: AppConfig.appwriteDatabaseId,
          tableId: AppConfig.colUserProfiles,
          rowId: rows.rows.first.$id,
          data: {
            'status': status,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          },
        );
      }
    }
  }

  Future<void> _execute(Map<String, dynamic> payload) async {
    try {
      final execution = await _functions.createExecution(
        functionId: 'manage-user',
        body: jsonEncode(payload),
        xasync: false,
        method: enums.ExecutionMethod.pOST,
      );
      if (execution.responseStatusCode != 200) {
        String message = 'Gagal memperbarui user.';
        try {
          final decoded =
              jsonDecode(execution.responseBody) as Map<String, dynamic>;
          message = decoded['message'] as String? ?? message;
        } catch (_) {}
        throw ServerFailure(message);
      }
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memperbarui user.',
        code: e.type,
      );
    }
  }

  static UserProfileItem _fromRow(models.Row row) {
    final d = row.data;
    final isBendahara = d['is_bendahara'] as bool? ?? false;
    final isSekretaris = d['is_sekretaris'] as bool? ?? false;
    return UserProfileItem(
      rowId: row.$id,
      userId: d['user_id'] as String? ?? '',
      name: d['name'] as String? ?? '',
      role: d['role'] as String? ?? 'jamaah',
      subRole: (d['sub_role'] as String?) ??
          (isBendahara
              ? 'bendahara'
              : isSekretaris
                  ? 'sekretaris'
                  : null),
      isBendahara: isBendahara,
      isSekretaris: isSekretaris,
      status: d['status'] as String? ?? 'pending',
    );
  }
}
