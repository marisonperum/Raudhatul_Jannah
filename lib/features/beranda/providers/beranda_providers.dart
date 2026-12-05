// ============================================================================
// PROVIDERS — profil majelis, struktur, dan beranda
// ============================================================================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/data_sources/content_remote_data_source.dart';
import '../data/repositories/beranda_repository_impl.dart';
import '../domain/entities/beranda_entities.dart';
import '../domain/repositories/beranda_repository.dart';
import '../../profil_majelis/data/repositories/majelis_profile_repository_impl.dart';
import '../../profil_majelis/domain/entities/majelis_profile_entity.dart';
import '../../profil_majelis/domain/repositories/majelis_profile_repository.dart';
import '../../struktur/data/repositories/organization_repository_impl.dart';
import '../../struktur/domain/entities/organization_member_entity.dart';
import '../../struktur/domain/repositories/organization_repository.dart';

// --- Shared data source ------------------------------------------------------
final contentRemoteDataSourceProvider = Provider<ContentRemoteDataSource>((ref) {
  return ContentRemoteDataSource();
});

// --- Profil majelis ------------------------------------------------------------
final majelisProfileRepositoryProvider = Provider<MajelisProfileRepository>((ref) {
  return MajelisProfileRepositoryImpl(ref.watch(contentRemoteDataSourceProvider));
});

final majelisProfileProvider =
    FutureProvider.autoDispose<MajelisProfile?>((ref) {
  return ref.watch(majelisProfileRepositoryProvider).getProfile();
});

// --- Struktur organisasi -------------------------------------------------------
final organizationRepositoryProvider = Provider<OrganizationRepository>((ref) {
  return OrganizationRepositoryImpl(ref.watch(contentRemoteDataSourceProvider));
});

final organizationMembersProvider =
    FutureProvider.autoDispose<List<OrganizationMember>>((ref) {
  return ref.watch(organizationRepositoryProvider).getMembers();
});

// --- Beranda -------------------------------------------------------------------
final berandaRepositoryProvider = Provider<BerandaRepository>((ref) {
  return BerandaRepositoryImpl(ref.watch(contentRemoteDataSourceProvider));
});

final nearestEventProvider = FutureProvider.autoDispose<BerandaEvent?>((ref) {
  return ref.watch(berandaRepositoryProvider).getNearestEvent();
});

final latestAnnouncementsProvider =
    FutureProvider.autoDispose<List<BerandaAnnouncement>>((ref) {
  return ref.watch(berandaRepositoryProvider).getLatestAnnouncements();
});

final activeDonationProgramProvider =
    FutureProvider.autoDispose<BerandaDonationProgram?>((ref) {
  return ref.watch(berandaRepositoryProvider).getActiveDonationProgram();
});

final cashSummaryProvider = FutureProvider.autoDispose<BerandaCashSummary>((ref) {
  return ref.watch(berandaRepositoryProvider).getCashSummary();
});

/// Helper pemformatan rupiah ringan (tanpa dependency intl di sini).
String formatRupiah(num value) {
  final negative = value < 0;
  var s = value.abs().round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    buffer.write(s[i]);
    final remaining = s.length - i - 1;
    if (remaining > 0 && remaining % 3 == 0) buffer.write('.');
  }
  return '${negative ? '-' : ''}Rp $buffer';
}
