// ============================================================================
// PROVIDERS — dewan asatidzah & pengajar
// Sumber data: tabel organization_structure (repo yang sudah ada).
// Filter sisi client: posisi mengandung 'ustadz' / 'ustadzah' / 'pengasuh'.
// ============================================================================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../beranda/providers/beranda_providers.dart';
import '../domain/entities/organization_member_entity.dart';

final ustadzListProvider =
    FutureProvider.autoDispose<List<OrganizationMember>>((ref) async {
  final members = await ref.watch(organizationRepositoryProvider).getMembers();
  return members
      .where((m) => _isUstadz(m.position))
      .toList();
});

/// True bila posisi mengandung 'ustadz'/'ustadzah'/'pengasuh'
/// (case-insensitive; 'ustadzah' sudah tercakup oleh 'ustadz').
bool _isUstadz(String position) {
  final p = position.toLowerCase();
  return p.contains('ustadz') || p.contains('pengasuh');
}
