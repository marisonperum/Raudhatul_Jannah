// ============================================================================
// CASH TRANSACTION ENTITY — domain layer
// ============================================================================
class CashTransaction {
  final String id;
  final String transactionType; // pemasukan | pengeluaran
  final String description;
  final double amount;
  final DateTime transactionDate;
  final String verificationStatus; // pending | verified | rejected
  final String verifiedBy;
  final DateTime? verifiedAt;
  final String createdBy;
  final String proofImage; // publicId Cloudinary atau URL penuh

  const CashTransaction({
    required this.id,
    required this.transactionType,
    required this.description,
    required this.amount,
    required this.transactionDate,
    required this.verificationStatus,
    required this.verifiedBy,
    required this.verifiedAt,
    required this.createdBy,
    this.proofImage = '',
  });

  bool get isVerified => verificationStatus == 'verified';
  bool get isPending => verificationStatus == 'pending';
  bool get isIncome => transactionType == 'pemasukan';

  static const String labelPemasukan = 'Pemasukan';
  static const String labelPengeluaran = 'Pengeluaran';

  static String labelOfType(String type) =>
      type == 'pemasukan' ? labelPemasukan : labelPengeluaran;

  static String labelOfStatus(String status) {
    switch (status) {
      case 'verified':
        return 'Terverifikasi';
      case 'rejected':
        return 'Ditolak';
      default:
        return 'Menunggu';
    }
  }
}
