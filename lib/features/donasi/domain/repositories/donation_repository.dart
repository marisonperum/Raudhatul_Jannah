// ============================================================================
// DONATION REPOSITORY — kontrak domain layer
// ============================================================================
import '../entities/donation_entities.dart';

abstract class DonationRepository {
  // ---- Program donasi ----
  Future<List<DonationProgram>> getPrograms({
    bool includeDrafts = false,
    int limit = 50,
  });

  Future<DonationProgram> createProgram({
    required String title,
    required String description,
    required double targetAmount,
    required String accountNumber,
    required String accountName,
    required DateTime startDate,
    DateTime? endDate,
    required String createdBy,
    bool asDraft = false,
  });

  Future<void> updateProgram(
    String id, {
    required String title,
    required String description,
    required double targetAmount,
    required String accountNumber,
    required String accountName,
    required DateTime startDate,
    DateTime? endDate,
    required String status,
  });

  Future<void> deleteProgram(String id);

  // ---- Donasi (riwayat per program) ----
  Future<List<Donation>> getDonations({String? programId, int limit = 100});

  /// Input donasi (jamaah bisa mengisi donasinya sendiri; status menunggu).
  /// [creatorTeams] = team yang diikuti pembuat (opsional).
  Future<Donation> createDonation({
    required String programId,
    required String donorName,
    required double amount,
    required DateTime donationDate,
    String note = '',
    required String createdBy,
    List<String> creatorTeams,
    bool isAnonymous,
    String proofImage,
  });

  /// Verifikasi donasi (Pengurus / Ketua / Super Admin): update status
  /// donasi, catat verifikator, dan tambahkan nominal ke collected_amount
  /// program (denormalisasi).
  Future<void> verifyDonation({
    required String donationId,
    required String programId,
    required double amount,
    String verifiedBy = '',
  });

  /// Tolak donasi (tidak dihitung ke program).
  Future<void> rejectDonation(String donationId, {String verifiedBy = ''});

  Future<void> deleteDonation(String donationId);
}
