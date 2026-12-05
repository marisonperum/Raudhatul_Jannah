// ============================================================================
// AUTH REPOSITORY IMPLEMENTATION — data layer
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../services/appwrite_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../data_sources/auth_remote_data_source.dart';
import '../models/user_profile_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;

  AuthRepositoryImpl(this._remote);

  @override
  Future<UserEntity> register({
    required String name,
    required String email,
    required String password,
    required String address,
    required String phone,
  }) async {
    models.User account;
    try {
      account = await _remote.createAccount(
        name: name,
        email: email,
        password: password,
      );
      await _remote.createSession(email: email, password: password);
      await _remote.createPendingProfile(
        uid: account.$id,
        name: name,
        email: email,
        phone: phone,
        address: address,
      );
    } on AppwriteException catch (e) {
      if (e.code == 409) {
        throw const AuthFailure('Email sudah terdaftar. Silakan masuk.');
      }
      if (e.code == 400) {
        throw AuthFailure(
          e.message ?? 'Data pendaftaran tidak valid.',
          code: e.type,
        );
      }
      throw ServerFailure(e.message ?? 'Pendaftaran gagal.', code: e.type);
    }
    return UserEntity(
      uid: account.$id,
      name: name,
      email: email,
      address: address,
      phone: phone,
      role: UserRole.jamaah,
      isBendahara: false,
      isSekretaris: false,
      status: UserStatus.pending,
    );
  }

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    try {
      await _remote.createSession(email: email, password: password);
    } on AppwriteException catch (e) {
      if (e.code == 401) {
        throw const AuthFailure('Email atau kata sandi salah.');
      }
      if (e.code == 429) {
        throw const AuthFailure('Terlalu banyak percobaan. Coba lagi nanti.');
      }
      throw ServerFailure(e.message ?? 'Gagal masuk.', code: e.type);
    }
    return _fetchProfile();
  }

  @override
  Future<UserEntity?> restoreSession() async {
    try {
      return await _fetchProfile();
    } on AppwriteException {
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<UserEntity> reloadProfile() => _fetchProfile();

  @override
  Future<void> saveFcmToken(String token) async {
    final account = await _remote.currentAccount();
    final row = await _remote.findProfile(account.$id);
    if (row == null) return;
    await _remote.updateFcmToken(profileRowId: row.$id, token: token);
  }

  Future<UserEntity> _fetchProfile() async {
    final account = await _remote.currentAccount();
    final row = await _remote.findProfile(account.$id);
    if (row == null) {
      // Akun auth ada tanpa profil (mis. dibuat dari console) —
      // buatkan profil pending agar alur approval tetap jalan.
      await _remote.createPendingProfile(
        uid: account.$id,
        name: account.name,
        email: account.email,
      );
      return UserEntity(
        uid: account.$id,
        name: account.name,
        email: account.email,
        role: UserRole.jamaah,
        isBendahara: false,
        isSekretaris: false,
        status: UserStatus.pending,
      );
    }

    // Auto-sync email if missing in row data
    final rowEmail = (row.data['email'] ?? '').toString();
    if (rowEmail.isEmpty && account.email.isNotEmpty) {
      try {
        await TablesDB(AppwriteService.client).updateRow(
          databaseId: AppConfig.appwriteDatabaseId,
          tableId: AppConfig.colUserProfiles,
          rowId: row.$id,
          data: {'email': account.email},
        );
      } catch (_) {}
    }

    return UserProfileModel.fromRow(account.email, row.data);
  }

  @override
  Future<void> logout() async {
    try {
      await _remote.deleteCurrentSession();
    } on AppwriteException {
      // Sesi sudah tidak ada — anggap logout berhasil.
    }
  }
}
