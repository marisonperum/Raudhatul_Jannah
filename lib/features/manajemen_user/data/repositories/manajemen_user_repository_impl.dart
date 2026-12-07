// ============================================================================
// IMPLEMENTASI REPOSITORY MANAJEMEN USER — data layer (Direct TablesDB & Functions)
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
        queries: [
          Query.orderAsc('name'),
          Query.limit(500),
        ],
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
      final profileRow = await _findProfileRow(userId);
      if (profileRow == null) {
        throw const ServerFailure('Profil pengguna tidak ditemukan di database.');
      }

      final effectiveRole = role.toLowerCase().trim();
      final effectiveSubRole = (effectiveRole == 'pengurus' && subRole != null && subRole.isNotEmpty) ? subRole : null;
      final isBendahara = effectiveSubRole == 'bendahara';
      final isSekretaris = effectiveSubRole == 'sekretaris';

      // 1. Panggil Appwrite Function 'manage-user' untuk sinkronisasi Team Memberships & Role server-side
      try {
        await _functions.createExecution(
          functionId: 'manage-user',
          body: jsonEncode({
            'action': 'set-role',
            'targetUserId': userId,
            'role': effectiveRole,
            'subRole': effectiveSubRole,
          }),
          xasync: false,
          method: enums.ExecutionMethod.pOST,
        );
      } catch (_) {
        // Fallback: teruskan ke update row lokal jika Function offline / belum dideploy
      }

      // 2. Selalu update row di tabel user_profiles untuk konsistensi DB & UI lokal
      final now = DateTime.now().toUtc().toIso8601String();
      await _tables.updateRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colUserProfiles,
        rowId: profileRow.$id,
        data: {
          'role': effectiveRole,
          'sub_role': effectiveSubRole,
          'is_bendahara': isBendahara,
          'is_sekretaris': isSekretaris,
          'updated_at': now,
        },
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memperbarui peran user: ${e.message}',
        code: e.type,
      );
    }
  }

  @override
  Future<void> setStatus({
    required String userId,
    required String status,
  }) async {
    try {
      final profileRow = await _findProfileRow(userId);
      if (profileRow == null) {
        throw const ServerFailure('Profil pengguna tidak ditemukan di database.');
      }

      final now = DateTime.now().toUtc().toIso8601String();
      await _tables.updateRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colUserProfiles,
        rowId: profileRow.$id,
        data: {
          'status': status,
          'updated_at': now,
        },
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memperbarui status user: ${e.message}',
        code: e.type,
      );
    }
  }

  @override
  Future<void> setHiddenStatus({
    required String userId,
    required bool isHidden,
  }) async {
    try {
      final profileRow = await _findProfileRow(userId);
      if (profileRow == null) {
        throw const ServerFailure('Profil pengguna tidak ditemukan di database.');
      }

      final now = DateTime.now().toUtc().toIso8601String();
      await _tables.updateRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colUserProfiles,
        rowId: profileRow.$id,
        data: {
          'is_hidden': isHidden,
          'status': isHidden ? 'nonaktif' : 'aktif',
          'updated_at': now,
        },
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memperbarui status hapus user: ${e.message}',
        code: e.type,
      );
    }
  }

  Future<models.Row?> _findProfileRow(String userId) async {
    try {
      final result = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colUserProfiles,
        queries: [Query.equal('user_id', userId), Query.limit(1)],
      );
      if (result.total == 0) return null;
      return result.rows.first;
    } catch (_) {
      return null;
    }
  }

  static UserProfileItem _fromRow(models.Row row) {
    final d = row.data;
    final subRole = d['sub_role'] as String?;
    final isBendahara = (d['is_bendahara'] as bool? ?? false) || subRole == 'bendahara';
    final isSekretaris = (d['is_sekretaris'] as bool? ?? false) || subRole == 'sekretaris';
    final isHidden = d['is_hidden'] as bool? ?? false;
    return UserProfileItem(
      rowId: row.$id,
      userId: d['user_id'] as String? ?? '',
      name: d['name'] as String? ?? '',
      role: d['role'] as String? ?? 'jamaah',
      subRole: subRole ??
          (isBendahara
              ? 'bendahara'
              : isSekretaris
                  ? 'sekretaris'
                  : null),
      isBendahara: isBendahara,
      isSekretaris: isSekretaris,
      isHidden: isHidden,
      status: d['status'] as String? ?? 'pending',
    );
  }
}
