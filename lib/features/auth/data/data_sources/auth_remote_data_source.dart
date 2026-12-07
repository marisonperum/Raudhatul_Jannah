// ============================================================================
// AUTH REMOTE DATA SOURCE — komunikasi langsung dengan Appwrite
// ============================================================================
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart' as enums;
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../services/appwrite_service.dart';

class AuthRemoteDataSource {
  final Account _account;
  final TablesDB _tables;
  final Functions _functions;

  AuthRemoteDataSource({
    Account? account,
    TablesDB? tables,
    Functions? functions,
  })  : _account = account ?? Account(AppwriteService.client),
        _tables = tables ?? TablesDB(AppwriteService.client),
        _functions = functions ?? Functions(AppwriteService.client);

  /// Buat akun auth Appwrite baru.
  Future<models.User> createAccount({
    required String name,
    required String email,
    required String password,
  }) {
    return _account.create(
      userId: ID.unique(),
      email: email,
      password: password,
      name: name,
    );
  }

  /// Buka sesi email + password.
  Future<models.Session> createSession({
    required String email,
    required String password,
  }) {
    return _account.createEmailPasswordSession(
      email: email,
      password: password,
    );
  }

  /// Akun sesi aktif (melempar error bila belum login).
  Future<models.User> currentAccount() => _account.get();

  /// Cari profil di tabel `user_profiles` berdasarkan user_id.
  Future<models.Row?> findProfile(String uid) async {
    final result = await _tables.listRows(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: AppConfig.colUserProfiles,
      queries: [Query.equal('user_id', uid), Query.limit(1)],
    );
    if (result.total == 0) return null;
    return result.rows.first;
  }

  /// Buat profil pending. Perubahan profil sensitif harus melalui Function
  /// server; klien tidak diberi izin update pada row ini.
  Future<models.Row> createPendingProfile({
    required String uid,
    required String name,
    required String email,
    String phone = '',
    String address = '',
  }) {
    final now = DateTime.now().toUtc().toIso8601String();
    return _tables.createRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: AppConfig.colUserProfiles,
      rowId: ID.unique(),
      permissions: [
        Permission.read(Role.users()),
        Permission.read(Role.user(uid)),
      ],
      data: {
        'user_id': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
        'role': 'jamaah',
        'is_bendahara': false,
        'is_sekretaris': false,
        'status': 'pending',
        'fcm_token': '',
        'created_at': now,
        'updated_at': now,
        'created_by': uid,
      },
    );
  }

  /// Simpan token FCM melalui Function server; jika Function gagal atau belum
  /// dikonfigurasi, fallback langsung ke TablesDB pada baris user_profiles.
  Future<void> updateFcmToken({required String token}) async {
    debugPrint('Sending FCM token to server: $token');
    Object? functionError;
    try {
      final execution = await _functions.createExecution(
        functionId: 'manage-user',
        body: jsonEncode({'action': 'set-fcm-token', 'token': token}),
        xasync: false,
        method: enums.ExecutionMethod.pOST,
      );
      if (execution.responseStatusCode == 200) {
        // Coba daftarkan push target ke Appwrite Account API secara langsung juga
        try {
          await _account.createPushTarget(
            targetId: ID.unique(),
            identifier: token,
          );
        } catch (_) {}
        return;
      }
      functionError = StateError(
        'Function manage-user HTTP ${execution.responseStatusCode}: '
        '${execution.responseBody}',
      );
    } catch (e) {
      functionError = e;
    }

    // Fallback langsung ke database dan Account Push Target jika Function Appwrite belum/gagal merespons
    try {
      final user = await _account.get();
      
      // Daftarkan target push ke Appwrite Auth (Auth -> Users -> Targets) agar muncul sebagai 'push'
      try {
        await _account.createPushTarget(
          targetId: ID.unique(),
          identifier: token,
        );
      } catch (targetErr) {
        debugPrint('Appwrite createPushTarget error: $targetErr');
      }

      final profileRow = await findProfile(user.$id);
      if (profileRow == null) {
        throw StateError('Profil user_profiles tidak ditemukan untuk ${user.$id}.');
      }
      await _tables.updateRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colUserProfiles,
        rowId: profileRow.$id,
        data: {
          'fcm_token': token,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
      );
    } catch (dbError) {
      throw StateError(
        'Gagal menyimpan token FCM (Function: $functionError | DB: $dbError).',
      );
    }
  }

  /// Perbarui informasi profil (nama, telepon, alamat) pada baris user_profiles & nama account.
  Future<void> updateUserProfile({
    required String uid,
    required String name,
    required String phone,
    required String address,
  }) async {
    final profileRow = await findProfile(uid);
    if (profileRow == null) {
      throw StateError('Profil user_profiles tidak ditemukan untuk $uid.');
    }
    final now = DateTime.now().toUtc().toIso8601String();
    await _tables.updateRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: AppConfig.colUserProfiles,
      rowId: profileRow.$id,
      data: {
        'name': name,
        'phone': phone,
        'address': address,
        'updated_at': now,
      },
    );
    try {
      await _account.updateName(name: name);
    } catch (_) {}
  }

  /// Perbarui kata sandi akun sesi aktif.
  Future<models.User> updatePassword({
    required String newPassword,
    required String oldPassword,
  }) {
    return _account.updatePassword(
      password: newPassword,
      oldPassword: oldPassword,
    );
  }

  /// Akhiri sesi aktif.
  Future<void> deleteCurrentSession() =>
      _account.deleteSession(sessionId: 'current');
}
