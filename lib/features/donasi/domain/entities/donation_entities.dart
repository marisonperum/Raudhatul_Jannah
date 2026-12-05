// ============================================================================
// DONATION ENTITIES — domain layer
// ============================================================================
class DonationProgram {
  final String id;
  final String title;
  final String description;
  final String bannerUrl;
  final double targetAmount;
  final double collectedAmount;
  final String accountNumber;
  final String accountName;
  final String status; // aktif | selesai | ditutup | draft
  final DateTime startDate;
  final DateTime? endDate;
  final String createdBy;

  const DonationProgram({
    required this.id,
    required this.title,
    required this.description,
    required this.bannerUrl,
    required this.targetAmount,
    required this.collectedAmount,
    required this.accountNumber,
    required this.accountName,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.createdBy,
  });

  bool get isActive => status == 'aktif';

  /// Progress 0.0 - 1.0 (dipakai progress bar donasi).
  double get progress {
    if (targetAmount <= 0) return 0;
    final p = collectedAmount / targetAmount;
    return p.clamp(0.0, 1.0);
  }

  int get progressPercent => (progress * 100).round();

  static String labelOfStatus(String status) {
    switch (status) {
      case 'aktif':
        return 'Aktif';
      case 'selesai':
        return 'Selesai';
      case 'ditutup':
        return 'Ditutup';
      default:
        return 'Draft';
    }
  }
}

class Donation {
  final String id;
  final String programId;
  final String donorName;
  final double amount;
  final DateTime donationDate;
  final String status; // menunggu | terverifikasi
  final String note;
  final String createdBy;
  final String verifiedBy;
  final bool isAnonymous;
  final String proofImage; // publicId Cloudinary atau URL penuh

  const Donation({
    required this.id,
    required this.programId,
    required this.donorName,
    required this.amount,
    required this.donationDate,
    required this.status,
    required this.note,
    required this.createdBy,
    this.verifiedBy = '',
    this.isAnonymous = false,
    this.proofImage = '',
  });

  bool get isVerified => status == 'terverifikasi';
  bool get isPending => status == 'menunggu' || status == 'pending';

  static String labelOfStatus(String status) =>
      status == 'terverifikasi' ? 'Terverifikasi' : 'Menunggu';
}
