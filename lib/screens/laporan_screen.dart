// ============================================================================
// LAPORAN KEUANGAN BULANAN — transaksi kas TERVERIFIKASI dari Appwrite
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../core/error/failure.dart';
import '../features/beranda/providers/beranda_providers.dart' show formatRupiah;
import '../features/kas/domain/entities/cash_entity.dart';
import '../features/kas/providers/kas_providers.dart';
import '../theme/app_theme.dart';

/// Tahun laporan terpilih (default: tahun berjalan).
final laporanYearProvider = StateProvider<int>((ref) => DateTime.now().year);

/// Transaksi kas TERVERIFIKASI untuk tahun terpilih.
final laporanCashProvider =
    FutureProvider.autoDispose<List<CashTransaction>>((ref) {
  final year = ref.watch(laporanYearProvider);
  return ref.watch(cashRepositoryProvider).getTransactions(
        verificationStatus: 'verified',
        year: year,
      );
});

const List<String> _namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

class _LaporanBulanan {
  final int bulan; // 1-12
  final List<CashTransaction> transaksi;
  const _LaporanBulanan(this.bulan, this.transaksi);

  double get pemasukan => transaksi
      .where((t) => t.isIncome)
      .fold(0, (sum, t) => sum + t.amount);
  double get pengeluaran => transaksi
      .where((t) => !t.isIncome)
      .fold(0, (sum, t) => sum + t.amount);
  double get selisih => pemasukan - pengeluaran;
  String get nama => _namaBulan[bulan - 1];
}

class LaporanScreen extends ConsumerWidget {
  const LaporanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final textSecondary = isDark ? Colors.white70 : AppColors.textSecondary;

    final tahun = ref.watch(laporanYearProvider);
    final transaksiAsync = ref.watch(laporanCashProvider);

    final tahunSekarang = DateTime.now().year;
    final pilihanTahun =
        List<int>.generate(5, (i) => tahunSekarang - i); // 5 tahun terakhir

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Laporan Keuangan & Export PDF',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---- Pemilih tahun ----
            Card(
              color: cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: DropdownButtonFormField<int>(
                  initialValue: tahun,
                  decoration: InputDecoration(
                    labelText: 'Pilih Tahun Laporan',
                    labelStyle: GoogleFonts.inter(color: textSecondary),
                    border: InputBorder.none,
                    icon: Icon(
                      Icons.calendar_month_rounded,
                      color: AppColors.emeraldPrimary,
                    ),
                  ),
                  dropdownColor: cardColor,
                  style: GoogleFonts.poppins(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                  items: pilihanTahun
                      .map(
                        (y) => DropdownMenuItem<int>(
                          value: y,
                          child: Text('Tahun $y'),
                        ),
                      )
                      .toList(),
                  onChanged: (y) {
                    if (y != null) {
                      ref.read(laporanYearProvider.notifier).state = y;
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            // ---- Konten: loading / error / data ----
            transaksiAsync.when(
              loading: () => SizedBox(
                height: 240,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(
                        color: AppColors.emeraldPrimary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Memuat laporan...',
                        style: GoogleFonts.inter(color: textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
              error: (err, _) => _ErrorLaporan(
                pesan: err is Failure
                    ? err.message
                    : 'Gagal memuat laporan keuangan.',
                warnaTeks: textSecondary,
                onRetry: () => ref.invalidate(laporanCashProvider),
              ),
              data: (transaksi) {
                // Kelompokkan per bulan (Januari-Desember).
                final perBulan = List<_LaporanBulanan>.generate(
                  12,
                  (i) => _LaporanBulanan(i + 1, const []),
                );
                final grouped = <int, List<CashTransaction>>{};
                for (final t in transaksi) {
                  final b = t.transactionDate.month.clamp(1, 12);
                  (grouped[b] ??= []).add(t);
                }
                final laporanBulanan = perBulan
                    .map(
                      (l) => _LaporanBulanan(
                        l.bulan,
                        grouped[l.bulan] ?? const [],
                      ),
                    )
                    .toList();

                final totalPemasukan = laporanBulanan
                    .fold<double>(0, (s, l) => s + l.pemasukan);
                final totalPengeluaran = laporanBulanan
                    .fold<double>(0, (s, l) => s + l.pengeluaran);
                final saldo = totalPemasukan - totalPengeluaran;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ---- Ringkasan tahunan ----
                    _KartuRingkasanTahunan(
                      tahun: tahun,
                      totalPemasukan: totalPemasukan,
                      totalPengeluaran: totalPengeluaran,
                      saldo: saldo,
                      jumlahTransaksi: transaksi.length,
                    ),
                    const SizedBox(height: 20),
                    // ---- Daftar per bulan ----
                    Text(
                      'Rincian Bulanan $tahun',
                      style: GoogleFonts.poppins(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...laporanBulanan.map(
                      (l) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _KartuBulanan(
                          laporan: l,
                          cardColor: cardColor,
                          textColor: textColor,
                          textSecondary: textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.emeraldPrimary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Mengunduh dokumen PDF Laporan Keuangan $tahun...',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.picture_as_pdf_rounded),
                        label: Text(
                          'Unduh Laporan PDF',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// WIDGET: ringkasan tahunan
// ============================================================================
class _KartuRingkasanTahunan extends StatelessWidget {
  final int tahun;
  final double totalPemasukan;
  final double totalPengeluaran;
  final double saldo;
  final int jumlahTransaksi;

  const _KartuRingkasanTahunan({
    required this.tahun,
    required this.totalPemasukan,
    required this.totalPengeluaran,
    required this.saldo,
    required this.jumlahTransaksi,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.emeraldDark,
            AppColors.emeraldPrimary,
            AppColors.greenSecondary,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RINGKASAN TAHUN $tahun • $jumlahTransaksi TRANSAKSI TERVERIFIKASI',
            style: GoogleFonts.inter(
              color: AppColors.goldSoft,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            formatRupiah(saldo),
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            'Saldo Bersih ${saldo >= 0 ? '(Surplus)' : '(Defisit)'}',
            style: GoogleFonts.inter(
              color: AppColors.goldSoft,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MiniStatBox(
                  label: 'Total Pemasukan',
                  nilai: formatRupiah(totalPemasukan),
                  warnaNilai: AppColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniStatBox(
                  label: 'Total Pengeluaran',
                  nilai: formatRupiah(totalPengeluaran),
                  warnaNilai: AppColors.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStatBox extends StatelessWidget {
  final String label;
  final String nilai;
  final Color warnaNilai;

  const _MiniStatBox({
    required this.label,
    required this.nilai,
    required this.warnaNilai,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.goldLuxury.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              color: AppColors.goldSoft,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            nilai,
            style: GoogleFonts.poppins(
              color: warnaNilai,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// WIDGET: kartu per bulan dengan expansion tile rincian transaksi
// ============================================================================
class _KartuBulanan extends StatelessWidget {
  final _LaporanBulanan laporan;
  final Color cardColor;
  final Color textColor;
  final Color textSecondary;

  const _KartuBulanan({
    required this.laporan,
    required this.cardColor,
    required this.textColor,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final selisihPositif = laporan.selisih >= 0;

    return Card(
      color: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: const Border(),
          collapsedShape: const Border(),
          leading: CircleAvatar(
            radius: 20,
            backgroundColor:
                AppColors.emeraldPrimary.withValues(alpha: 0.12),
            child: Text(
              '${laporan.bulan}',
              style: GoogleFonts.poppins(
                color: AppColors.emeraldPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          title: Text(
            laporan.nama,
            style: GoogleFonts.poppins(
              color: textColor,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          subtitle: Text(
            '${laporan.transaksi.length} transaksi • Selisih '
            '${selisihPositif ? '+' : '-'}${formatRupiah(laporan.selisih.abs())}',
            style: GoogleFonts.inter(color: textSecondary, fontSize: 12),
          ),
          trailing: Text(
            '${selisihPositif ? '+' : '-'}${formatRupiah(laporan.selisih.abs())}',
            style: GoogleFonts.poppins(
              color: selisihPositif ? AppColors.success : AppColors.danger,
              fontWeight: FontWeight.w700,
            ),
          ),
          children: [
            if (laporan.transaksi.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Belum ada transaksi terverifikasi bulan ini.',
                  style: GoogleFonts.inter(color: textSecondary, fontSize: 13),
                ),
              )
            else ...[
              _BarisRingkas(
                label: 'Pemasukan',
                nilai: formatRupiah(laporan.pemasukan),
                warna: AppColors.success,
              ),
              const SizedBox(height: 6),
              _BarisRingkas(
                label: 'Pengeluaran',
                nilai: formatRupiah(laporan.pengeluaran),
                warna: AppColors.warning,
              ),
              const Divider(height: 24),
              ...laporan.transaksi.map(
                (t) => _BarisTransaksi(
                  transaksi: t,
                  textSecondary: textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BarisRingkas extends StatelessWidget {
  final String label;
  final String nilai;
  final Color warna;

  const _BarisRingkas({
    required this.label,
    required this.nilai,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Total $label:',
          style: GoogleFonts.inter(fontSize: 13),
        ),
        Text(
          nilai,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: warna,
          ),
        ),
      ],
    );
  }
}

class _BarisTransaksi extends StatelessWidget {
  final CashTransaction transaksi;
  final Color textSecondary;

  const _BarisTransaksi({
    required this.transaksi,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaksi.isIncome;
    final tanggal = DateFormat('dd MMM yyyy').format(transaksi.transactionDate);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: (isIncome ? AppColors.success : AppColors.warning)
                .withValues(alpha: 0.15),
            child: Icon(
              isIncome
                  ? Icons.south_west_rounded
                  : Icons.north_east_rounded,
              size: 16,
              color: isIncome ? AppColors.success : AppColors.warning,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaksi.description.isEmpty
                      ? 'Tanpa deskripsi'
                      : transaksi.description,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${CashTransaction.labelOfType(transaksi.transactionType)} • $tanggal',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${isIncome ? '+' : '-'}${formatRupiah(transaksi.amount)}',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isIncome ? AppColors.success : AppColors.warning,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// WIDGET: state error dengan tombol coba lagi
// ============================================================================
class _ErrorLaporan extends StatelessWidget {
  final String pesan;
  final Color warnaTeks;
  final VoidCallback onRetry;

  const _ErrorLaporan({
    required this.pesan,
    required this.warnaTeks,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.danger,
            size: 40,
          ),
          const SizedBox(height: 12),
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(color: warnaTeks, fontSize: 13),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 44,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emeraldPrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(
                'Coba Lagi',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
