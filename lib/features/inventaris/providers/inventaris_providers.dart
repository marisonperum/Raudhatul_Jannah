// ============================================================================
// PROVIDERS — inventaris
// ============================================================================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/entities/user_entity.dart';
import '../../auth/providers/auth_providers.dart';
import '../../agenda/providers/agenda_providers.dart'
    show canManageContent, canDeleteContent;
import '../data/repositories/inventory_repository_impl.dart';
import '../domain/entities/inventory_entity.dart';
import '../domain/repositories/inventory_repository.dart';

final inventarisRepositoryProvider = Provider<InventoryRepository>((ref) {
  return InventoryRepositoryImpl();
});

final inventarisListProvider =
    FutureProvider.autoDispose<List<InventoryItem>>((ref) {
  return ref.watch(inventarisRepositoryProvider).getItems();
});

/// Kelola inventaris (tambah/edit): Pengurus, Ketua, Super Admin
/// (sesuai permission create/update koleksi).
bool bisaKelolaInventaris(UserEntity? user) {
  return canManageContent(user);
}

/// Hapus inventaris: hanya Ketua / Super Admin (sesuai permission delete
/// koleksi Appwrite).
bool bisaHapusInventaris(UserEntity? user) {
  return canDeleteContent(user);
}

/// UID user aktif untuk kolom created_by (string kosong bila belum login).
final currentUidProvider = Provider<String>((ref) {
  return ref.watch(authStateProvider).valueOrNull?.uid ?? '';
});
