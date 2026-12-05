// ============================================================================
// CASH REPOSITORY — kontrak domain layer
// ============================================================================
import '../entities/cash_entity.dart';

abstract class CashRepository {
  /// Daftar transaksi kas. [verificationStatus] null/''/'Semua' = semua
  /// (hanya tim pengelola; user biasa hanya melihat verified dari server).
  Future<List<CashTransaction>> getTransactions({
    String verificationStatus = 'Semua',
    int? year,
    int limit = 100,
  });

  Future<CashTransaction> createTransaction({
    required String transactionType,
    required String description,
    required double amount,
    required DateTime transactionDate,
    required String createdBy,

    /// Team yang diikuti pembuat (Appwrite melarang user memberi permission
    /// team yang tidak dia ikuti). Contoh: ['ketua'] untuk Ketua.
    List<String> creatorTeams,
    String proofImage,
  });

  Future<void> updateTransaction(
    String id, {
    required String transactionType,
    required String description,
    required double amount,
    required DateTime transactionDate,
  });

  /// Verifikasi / tolak transaksi (Ketua / Super Admin).
  /// [status] = 'verified' | 'rejected'.
  Future<void> setVerificationStatus(
    String id, {
    required String status,
    required String verifiedBy,
  });

  Future<void> deleteTransaction(String id);
}
