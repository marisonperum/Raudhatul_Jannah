// ============================================================================
// PROVIDERS — donasi (program & riwayat donasi)
// ============================================================================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/entities/user_entity.dart';
import '../../auth/providers/auth_providers.dart';
import '../../agenda/providers/agenda_providers.dart' show canManageContent;
import '../data/repositories/donation_repository_impl.dart';
import '../domain/entities/donation_entities.dart';
import '../domain/repositories/donation_repository.dart';

final donationRepositoryProvider = Provider<DonationRepository>((ref) {
  return DonationRepositoryImpl();
});

/// Semua program (termasuk draft bila user pengelola).
final donationProgramsProvider =
    FutureProvider.autoDispose<List<DonationProgram>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  return ref.watch(donationRepositoryProvider).getPrograms(
        includeDrafts: canManageContent(user),
      );
});

/// Riwayat donasi per program (family by programId; '' = semua).
final donationsByProgramProvider = FutureProvider.autoDispose
    .family<List<Donation>, String>((ref, programId) {
  return ref.watch(donationRepositoryProvider).getDonations(
        programId: programId.isEmpty ? null : programId,
      );
});

/// Verifikasi donasi: Pengurus, Ketua, atau Super Admin.
bool canVerifyDonation(UserEntity? user) {
  return canManageContent(user);
}

/// Nama donatur yang boleh tampil. Mode "Hamba Allah" menyembunyikan
/// identitas dari publik — pengurus/ketua/super admin tetap melihat
/// nama aslinya.
String donorDisplayName(Donation donation, UserEntity? viewer) {
  if (!donation.isAnonymous) return donation.donorName;
  final isAdmin = canManageContent(viewer);
  return isAdmin ? '${donation.donorName} (Hamba Allah)' : 'Hamba Allah';
}
