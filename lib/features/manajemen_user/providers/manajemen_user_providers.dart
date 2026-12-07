// ============================================================================
// PROVIDERS — manajemen user (Super Admin & Admin Panel)
// ============================================================================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../jamaah/providers/jamaah_providers.dart';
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
    'total': users.where((u) => !u.isHidden).length,
    'pending': users.where((u) => u.isPending).length,
    'aktif': users.where((u) => u.isAktif).length,
    'nonaktif': users.where((u) => u.isNonaktif).length,
    'pengurus': users.where((u) => (u.role == 'pengurus' || u.role == 'ketua' || u.role == 'super_admin') && !u.isHidden).length,
    'jamaah': users.where((u) => u.role == 'jamaah' && !u.isHidden).length,
    'hidden': users.where((u) => u.isHidden).length,
  };
  return stats;
});

/// Helper terpusat untuk memutus cache & me-refresh seluruh provider user, jamaah & statistik secara real-time
void refreshAllUserProviders(WidgetRef ref) {
  ref.invalidate(userListProvider);
  ref.invalidate(jamaahListProvider);
}
