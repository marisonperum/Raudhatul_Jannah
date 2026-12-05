// ============================================================================
// BERANDA REPOSITORY — kontrak domain layer
// ============================================================================
import '../entities/beranda_entities.dart';

abstract class BerandaRepository {
  /// Agenda `published` terdekat yang belum lewat; null bila tidak ada.
  Future<BerandaEvent?> getNearestEvent();

  /// Pengumuman terbaru, maksimal [limit].
  Future<List<BerandaAnnouncement>> getLatestAnnouncements({int limit = 3});

  /// Program donasi aktif pertama; null bila tidak ada.
  Future<BerandaDonationProgram?> getActiveDonationProgram();

  /// Saldo kas = total pemasukan terverifikasi - pengeluaran terverifikasi.
  Future<BerandaCashSummary> getCashSummary();
}
