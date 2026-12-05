// ============================================================================
// PROVIDERS — agenda publik: layar Kegiatan (semua kategori, termasuk kajian)
// dan pratinjau kajian di dashboard.
// ============================================================================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../beranda/providers/beranda_providers.dart';
import '../domain/entities/agenda_entity.dart';
import 'agenda_providers.dart';

/// Mengosongkan cache semua provider yang diturunkan dari koleksi `events`.
/// Wajib dipanggil setelah create/update/delete agenda agar layar Kegiatan,
/// Kajian, Agenda, dan kartu Agenda Terdekat di beranda menampilkan data baru.
void invalidateEventCaches(WidgetRef ref) {
  ref.invalidate(agendaListProvider);
  ref.invalidate(kegiatanListProvider);
  ref.invalidate(kajianListProvider);
  ref.invalidate(nearestEventProvider);
}

/// Semua event published (kajian, rapat, dll) — layar Kegiatan menampilkannya
/// dalam satu daftar dengan filter chip kategori.
final kegiatanListProvider =
    FutureProvider.autoDispose<List<AgendaEvent>>((ref) async {
  return ref
      .watch(agendaRepositoryProvider)
      .getEvents(includeDrafts: false);
});

/// Event published dengan kategori 'kajian' saja.
final kajianListProvider =
    FutureProvider.autoDispose<List<AgendaEvent>>((ref) {
  return ref
      .watch(agendaRepositoryProvider)
      .getEvents(includeDrafts: false, category: 'kajian');
});
