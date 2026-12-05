// ============================================================================
// AUTH PROVIDERS — Riverpod state & controller
// ============================================================================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/error/failure.dart';
import '../../../services/fcm_service.dart';
import '../data/data_sources/auth_remote_data_source.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../domain/entities/user_entity.dart';
import '../domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(AuthRemoteDataSource());
});

/// State autentikasi global: null = belum login / sesi tidak valid.
final authStateProvider =
    AsyncNotifierProvider<AuthController, UserEntity?>(AuthController.new);

class AuthController extends AsyncNotifier<UserEntity?> {
  @override
  Future<UserEntity?> build() async {
    try {
      final user = await ref.read(authRepositoryProvider).restoreSession();
      if (user != null) _registerPush(user);
      return user;
    } catch (_) {
      return null;
    }
  }

  /// Registrasi push notification: minta izin, ambil token, subscribe topic,
  /// dan simpan token ke profil. Gagal FCM tidak boleh menggagalkan login.
  void _registerPush(UserEntity user) {
    Future(() async {
      try {
        final topics = <String>[AppConfig.fcmTopicAll];
        if (user.role == UserRole.pengurus || user.isBendahara) {
          topics.add(AppConfig.fcmTopicPengurus);
        }
        if (user.role == UserRole.ketua || user.role == UserRole.superAdmin) {
          topics.add(AppConfig.fcmTopicKetua);
        }
        await FcmService.subscribeTopics(topics);
        final token = await FcmService.requestPermissionAndGetToken();
        if (token != null) {
          await ref.read(authRepositoryProvider).saveFcmToken(token);
          FcmService.onTokenRefresh((newToken) {
            ref.read(authRepositoryProvider).saveFcmToken(newToken);
          });
        }
      } catch (_) {
        // FCM opsional — abaikan kegagalan.
      }
    });
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = await ref.read(authRepositoryProvider).login(
            email: email,
            password: password,
          );
      if (user.status == UserStatus.aktif) _registerPush(user);
      return user;
    });
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String address,
    required String phone,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(authRepositoryProvider).register(
            name: name,
            email: email,
            password: password,
            address: address,
            phone: phone,
          );
    });
  }

  /// Ambil ulang profil (cek status persetujuan).
  Future<void> refreshProfile() async {
    final current = state.valueOrNull;
    if (current == null) return;
    state = await AsyncValue.guard(() async {
      return ref.read(authRepositoryProvider).reloadProfile();
    });
  }

  Future<void> logout() async {
    try {
      await FcmService.unsubscribeAll().timeout(const Duration(seconds: 5));
    } catch (_) {
      // FCM opsional — lanjutkan logout.
    }
    try {
      await ref.read(authRepositoryProvider).logout();
    } catch (_) {
      // Kegagalan server (mis. perangkat offline) tidak boleh menggagalkan
      // logout lokal — state sesi tetap dibuang.
    }
    state = const AsyncData(null);
  }

  /// Pesan error yang siap ditampilkan ke user.
  static String errorMessage(Object error) {
    if (error is Failure) return error.message;
    return 'Terjadi kesalahan. Periksa koneksi internet Anda.';
  }
}
