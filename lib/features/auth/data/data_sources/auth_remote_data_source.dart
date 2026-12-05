// ============================================================================
// AUTH REMOTE DATA SOURCE — komunikasi langsung dengan Appwrite
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../services/appwrite_service.dart';

class AuthRemoteDataSource {
  final Account _account;
  final TablesDB _tables;

  AuthRemoteDataSource({Account? account, TablesDB? tables})
      : _account = account ?? Account(AppwriteService.client),
        _tables = tables ?? TablesDB(AppwriteService.client);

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

  /// Buat profil jamaah berstatus `pending` dengan row-level permission:
  /// hanya pemilik yang boleh baca/update; ketua & pengurus hanya baca.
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
        Permission.update(Role.users()),
        Permission.read(Role.user(uid)),
        Permission.update(Role.user(uid)),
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

  /// Simpan token FCM ke baris profil milik user sendiri
  /// (baris user_profiles memiliki permission update(user:self)).
  Future<void> updateFcmToken({
    required String profileRowId,
    required String token,
  }) {
    return _tables.updateRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: AppConfig.colUserProfiles,
      rowId: profileRowId,
      data: {'fcm_token': token, 'updated_at': DateTime.now().toUtc().toIso8601String()},
    );
  }

  /// Akhiri sesi aktif.
  Future<void> deleteCurrentSession() => _account.deleteSession(sessionId: 'current');
}
