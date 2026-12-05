// ============================================================================
// PROVIDERS — agenda & pengumuman
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/appwrite_service.dart';
import '../data/repositories/agenda_repository_impl.dart';
import '../domain/entities/agenda_entity.dart';
import '../domain/repositories/agenda_repository.dart';
import '../../auth/domain/entities/user_entity.dart';
import '../../auth/providers/auth_providers.dart';
import '../../pengumuman/data/repositories/pengumuman_repository_impl.dart';
import '../../pengumuman/domain/entities/pengumuman_entity.dart';
import '../../pengumuman/domain/repositories/pengumuman_repository.dart';

// --- Agenda ------------------------------------------------------------------
final agendaRepositoryProvider = Provider<AgendaRepository>((ref) {
  return AgendaRepositoryImpl(tables: TablesDB(AppwriteService.client));
});

/// Filter kategori aktif untuk layar agenda.
final agendaCategoryFilterProvider = StateProvider<String>((ref) => 'Semua');

final agendaListProvider = FutureProvider.autoDispose<List<AgendaEvent>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  final category = ref.watch(agendaCategoryFilterProvider);
  final canManage = user != null &&
      (user.role == UserRole.pengurus ||
          user.role == UserRole.ketua ||
          user.role == UserRole.superAdmin);
  return ref.watch(agendaRepositoryProvider).getEvents(
        includeDrafts: canManage,
        category: category,
      );
});

// --- Pengumuman ----------------------------------------------------------------
final pengumumanRepositoryProvider = Provider<PengumumanRepository>((ref) {
  return PengumumanRepositoryImpl(tables: TablesDB(AppwriteService.client));
});

final pengumumanListProvider =
    FutureProvider.autoDispose<List<PengumumanItem>>((ref) {
  return ref.watch(pengumumanRepositoryProvider).getAnnouncements();
});

/// Hanya Pengurus/Ketua/Super Admin yang boleh mengelola konten.
bool canManageContent(UserEntity? user) {
  return user != null &&
      (user.role == UserRole.pengurus ||
          user.role == UserRole.ketua ||
          user.role == UserRole.superAdmin);
}

/// Hanya Ketua/Super Admin yang boleh menghapus (sesuai permission Appwrite).
bool canDeleteContent(UserEntity? user) {
  return user != null &&
      (user.role == UserRole.ketua || user.role == UserRole.superAdmin);
}
