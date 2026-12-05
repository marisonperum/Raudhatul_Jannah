// ============================================================================
// PROVIDERS — manajemen user (Super Admin)
// ============================================================================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/manajemen_user_repository_impl.dart';
import '../domain/entities/user_profile_item.dart';
import '../domain/repositories/manajemen_user_repository.dart';

final manajemenUserRepositoryProvider = Provider<ManajemenUserRepository>((ref) {
  return ManajemenUserRepositoryImpl();
});

final userListProvider =
    FutureProvider.autoDispose<List<UserProfileItem>>((ref) {
  return ref.watch(manajemenUserRepositoryProvider).listUsers();
});

/// Statistik ringkas dari daftar user.
final userStatsProvider = Provider<Map<String, int>>((ref) {
  final users = ref.watch(userListProvider).valueOrNull ?? const [];
  final stats = <String, int>{
    'total': users.length,
    'pending': users.where((u) => u.isPending).length,
    'aktif': users.where((u) => u.isAktif).length,
    'nonaktif': users.where((u) => u.isNonaktif).length,
  };
  return stats;
});
