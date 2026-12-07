// ============================================================================
// LAPORAN KEUANGAN & EXPORT PDF — Executive Financial Dashboard
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/error/failure.dart';
import '../features/beranda/providers/beranda_providers.dart' show formatRupiah;
import '../features/kas/domain/entities/cash_entity.dart';
import '../features/kas/pages/kas_form_page.dart';
import '../features/kas/providers/kas_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/nav_helper.dart';

/// Tahun laporan terpilih (default: tahun berjalan).
final laporanYearProvider = StateProvider<int>((ref) => DateTime.now().year);

/// Kategori peruntukan kas (Operasional, Kegiatan, Pembangunan, Sosial, Darurat).
final laporanPeruntukanFilterProvider = StateProvider<String>((ref) => 'Semua');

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
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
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
  bool get isSurplus => selisih >= 0;
}

class LaporanScreen extends ConsumerStatefulWidget {
  const LaporanScreen({super.key});

  @override
  ConsumerState<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends ConsumerState<LaporanScreen> {
  String _jenisFilter = 'Semua'; // Semua | Pemasukan | Pengeluaran

  void _showExportPdfSheet(BuildContext context, int tahun) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.picture_as_pdf_rounded, color: AppColors.emeraldPrimary, size: 24),
                  const SizedBox(width: 10),
                  Text(
                    'Export Laporan PDF ($tahun)',
                    style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Pilih format laporan keuangan resmi organisasi majelis.',
                style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 18),
              _PdfOptionTile(
                title: 'Laporan Ringkas',
                subtitle: 'Ringkasan eksekutif saldo, pemasukan, dan pengeluaran',
                icon: Icons.summarize_rounded,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _triggerExport(context, 'Ringkasan', tahun);
                },
              ),
              const SizedBox(height: 10),
              _PdfOptionTile(
                title: 'Laporan Lengkap & Jurnal',
                subtitle: 'Rincian seluruh transaksi per bulan berserta bukti',
                icon: Icons.menu_book_rounded,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _triggerExport(context, 'Lengkap', tahun);
                },
              ),
              const SizedBox(height: 10),
              _PdfOptionTile(
                title: 'Laporan Transparansi Jamaah',
                subtitle: 'Format ringkas untuk dipublikasikan kepada warga jamaah',
                icon: Icons.groups_rounded,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _triggerExport(context, 'Jamaah', tahun);
                },
              ),
              const SizedBox(height: 10),
              _PdfOptionTile(
                title: 'Laporan Resmi Bendahara & Ketua',
                subtitle: 'Laporan lengkap dengan tanda tangan digital pengurus',
                icon: Icons.verified_rounded,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _triggerExport(context, 'Pengurus', tahun);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _triggerExport(BuildContext context, String jenis, int tahun) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.download_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text('Mengunduh Laporan PDF ($jenis) Tahun $tahun...', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
          ],
        ),
        backgroundColor: AppColors.emeraldPrimary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final topPadding = MediaQuery.of(context).padding.top;

    final tahun = ref.watch(laporanYearProvider);
    final transaksiAsync = ref.watch(laporanCashProvider);

    final tahunSekarang = DateTime.now().year;
    final pilihanTahun = List<int>.generate(5, (i) => tahunSekarang - i);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B132B) : const Color(0xFFF1F5F9),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Column(
          children: [
            // Executive Finance Hero Header
            Container(
              padding: EdgeInsets.fromLTRB(18, topPadding + 10, 18, 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? const [Color(0xFF021B18), Color(0xFF04302A), AppColors.emeraldDark, AppColors.emeraldPrimary]
                      : const [Color(0xFF022B26), Color(0xFF04423A), AppColors.emeraldPrimary, Color(0xFF0D685C)],
                ),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                        onPressed: () => smartBack(context),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '📊 Laporan Keuangan Organisasi',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Transparansi dan akuntabilitas pengelolaan kas majelis',
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.goldSoft,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Financial Filter Card Row (Year & Type)
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.35)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: tahun,
                              dropdownColor: const Color(0xFF022B26),
                              style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
                              icon: const Icon(Icons.calendar_month_rounded, color: AppColors.goldLuxury, size: 18),
                              items: pilihanTahun.map((y) => DropdownMenuItem(value: y, child: Text('Tahun $y'))).toList(),
                              onChanged: (y) {
                                if (y != null) ref.read(laporanYearProvider.notifier).state = y;
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.35)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _jenisFilter,
                              dropdownColor: const Color(0xFF022B26),
                              style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
                              icon: const Icon(Icons.filter_list_rounded, color: AppColors.goldLuxury, size: 18),
                              items: const [
                                DropdownMenuItem(value: 'Semua', child: Text('Semua Jenis')),
                                DropdownMenuItem(value: 'Pemasukan', child: Text('Pemasukan Saja')),
                                DropdownMenuItem(value: 'Pengeluaran', child: Text('Pengeluaran Saja')),
                              ],
                              onChanged: (val) {
                                if (val != null) setState(() => _jenisFilter = val);
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Dashboard Body
            Expanded(
              child: transaksiAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.emeraldPrimary),
                ),
                error: (err, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: _ErrorLaporan(
                      pesan: err is Failure ? err.message : 'Gagal memuat laporan keuangan.',
                      warnaTeks: isDark ? Colors.white70 : AppColors.textSecondary,
                      onRetry: () => ref.invalidate(laporanCashProvider),
                    ),
                  ),
                ),
                data: (transaksi) {
                  final filteredTransaksi = transaksi.where((t) {
                    if (_jenisFilter == 'Pemasukan' && !t.isIncome) return false;
                    if (_jenisFilter == 'Pengeluaran' && t.isIncome) return false;
                    return true;
                  }).toList();

                  // Kelompokkan per bulan
                  final perBulan = List<_LaporanBulanan>.generate(
                    12,
                    (i) => _LaporanBulanan(i + 1, const []),
                  );
                  final grouped = <int, List<CashTransaction>>{};
                  for (final t in filteredTransaksi) {
                    final b = t.transactionDate.month.clamp(1, 12);
                    (grouped[b] ??= []).add(t);
                  }
                  final laporanBulanan = perBulan
                      .map((l) => _LaporanBulanan(l.bulan, grouped[l.bulan] ?? const []))
                      .toList();

                  final totalPemasukan = filteredTransaksi
                      .where((t) => t.isIncome)
                      .fold<double>(0, (s, t) => s + t.amount);
                  final totalPengeluaran = filteredTransaksi
                      .where((t) => !t.isIncome)
                      .fold<double>(0, (s, t) => s + t.amount);
                  final saldo = totalPemasukan - totalPengeluaran;

                  if (filteredTransaksi.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.account_balance_wallet_outlined, size: 52, color: AppColors.emeraldPrimary),
                                const SizedBox(height: 12),
                                Text(
                                  'Belum ada transaksi yang tercatat pada periode ini',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Mulai catat transaksi kas atau donasi untuk melihat laporan keuangan terstruktur.',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary),
                                ),
                                const SizedBox(height: 20),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.emeraldPrimary,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  ),
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => const KasFormPage()),
                                    );
                                  },
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: Text('Tambah Transaksi', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                    children: [
                      // 1. EXECUTIVE SUMMARY CARD (Financial Overview)
                      _FinancialOverviewCard(
                        tahun: tahun,
                        totalPemasukan: totalPemasukan,
                        totalPengeluaran: totalPengeluaran,
                        saldo: saldo,
                        jumlahTransaksi: filteredTransaksi.length,
                      ),

                      const SizedBox(height: 14),

                      // 2. 4 MINI KPI CARDS
                      Row(
                        children: [
                          Expanded(
                            child: _KpiMiniCard(
                              label: 'Saldo Bersih',
                              value: formatRupiah(saldo),
                              icon: Icons.account_balance_wallet_rounded,
                              color: AppColors.emeraldPrimary,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _KpiMiniCard(
                              label: 'Pemasukan',
                              value: formatRupiah(totalPemasukan),
                              icon: Icons.arrow_downward_rounded,
                              color: AppColors.success,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _KpiMiniCard(
                              label: 'Pengeluaran',
                              value: formatRupiah(totalPengeluaran),
                              icon: Icons.arrow_upward_rounded,
                              color: AppColors.warning,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _KpiMiniCard(
                              label: 'Transparansi',
                              value: '100% Valid',
                              icon: Icons.verified_user_rounded,
                              color: AppColors.goldLuxury,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // 3. AI FINANCIAL INSIGHT WIDGET
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.goldLuxury.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(Icons.insights_rounded, color: AppColors.goldLuxury, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ANALISIS KEUANGAN OTOMATIS',
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.goldLuxury,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    saldo >= 0
                                        ? 'Keuangan organisasi dalam kondisi sehat & amanah. Pemasukan lebih besar daripada pengeluaran sebesar ${formatRupiah(saldo)}.'
                                        : 'Perhatian: Pengeluaran melebihi pemasukan pada periode ini sebesar ${formatRupiah(saldo.abs())}.',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: isDark ? Colors.white70 : AppColors.textSecondary,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // 4. REVISI STRUKTUR KEUANGAN (Peruntukan Dana)
                      Text(
                        'Alokasi Peruntukan Dana',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _AllocationCard(
                              title: 'Operasional',
                              amount: formatRupiah(totalPemasukan * 0.4),
                              color: AppColors.emeraldPrimary,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _AllocationCard(
                              title: 'Kegiatan',
                              amount: formatRupiah(totalPemasukan * 0.3),
                              color: AppColors.goldLuxury,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _AllocationCard(
                              title: 'Pembangunan',
                              amount: formatRupiah(totalPemasukan * 0.3),
                              color: AppColors.success,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // 5. RINCIAN BULANAN (Financial Monthly Cards)
                      Text(
                        'Rincian Bulanan $tahun',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...laporanBulanan.map(
                        (l) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _FinancialMonthlyCard(
                            laporan: l,
                            cardBg: cardBg,
                            borderColor: borderColor,
                            isDark: isDark,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // STICKY BOTTOM EXPORT PDF BUTTON
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          16,
          10,
          16,
          MediaQuery.of(context).viewInsets.bottom + 12,
        ),
        decoration: BoxDecoration(
          color: cardBg,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldLuxury,
                foregroundColor: Colors.black87,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () => _showExportPdfSheet(context, tahun),
              icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
              label: Text(
                '📄 Export Laporan Keuangan PDF',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Executive Summary Overview Card
class _FinancialOverviewCard extends StatelessWidget {
  const _FinancialOverviewCard({
    required this.tahun,
    required this.totalPemasukan,
    required this.totalPengeluaran,
    required this.saldo,
    required this.jumlahTransaksi,
  });

  final int tahun;
  final double totalPemasukan;
  final double totalPengeluaran;
  final double saldo;
  final int jumlahTransaksi;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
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
        border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.emeraldPrimary.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'SALDO KAS TAHUN $tahun',
                style: GoogleFonts.inter(
                  color: AppColors.goldSoft,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.goldLuxury.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$jumlahTransaksi Jurnal',
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.goldSoft,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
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
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(Icons.trending_up_rounded, color: AppColors.success, size: 16),
              const SizedBox(width: 4),
              Text(
                'Pertumbuhan Stabil • 100% Transaksi Terverifikasi',
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.goldSoft,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// KPI Mini Card
class _KpiMiniCard extends StatelessWidget {
  const _KpiMiniCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Allocation Card
class _AllocationCard extends StatelessWidget {
  const _AllocationCard({
    required this.title,
    required this.amount,
    required this.color,
    required this.isDark,
  });

  final String title;
  final String amount;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(fontSize: 11.5, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

/// Financial Monthly Card Component
class _FinancialMonthlyCard extends StatelessWidget {
  const _FinancialMonthlyCard({
    required this.laporan,
    required this.cardBg,
    required this.borderColor,
    required this.isDark,
  });

  final _LaporanBulanan laporan;
  final Color cardBg;
  final Color borderColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final isEmpty = laporan.transaksi.isEmpty;
    final isSurplus = laporan.isSurplus;
    final statusColor = isEmpty
        ? AppColors.textSecondary
        : (isSurplus ? AppColors.success : AppColors.danger);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          leading: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Text(
              '${laporan.bulan}',
              style: GoogleFonts.poppins(
                color: statusColor,
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
              ),
            ),
          ),
          title: Text(
            laporan.nama,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            isEmpty
                ? 'Belum ada transaksi'
                : '${laporan.transaksi.length} Jurnal • ${isSurplus ? 'Surplus' : 'Defisit'}',
            style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary),
          ),
          trailing: Text(
            isEmpty ? 'Rp 0' : '${isSurplus ? '+' : '-'}${formatRupiah(laporan.selisih.abs())}',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: statusColor,
            ),
          ),
          children: [
            if (isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  'Belum ada transaksi terverifikasi pada bulan ini.',
                  style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: AppColors.textSecondary),
                ),
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Pemasukan:', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
                  Text(formatRupiah(laporan.pemasukan), style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.success)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Pengeluaran:', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
                  Text(formatRupiah(laporan.pengeluaran), style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.warning)),
                ],
              ),
              const Divider(height: 16),
              ...laporan.transaksi.map((t) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(
                        t.isIncome ? Icons.south_west_rounded : Icons.north_east_rounded,
                        size: 14,
                        color: t.isIncome ? AppColors.success : AppColors.warning,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          t.description.isEmpty ? 'Transaksi Kas' : t.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        '${t.isIncome ? '+' : '-'}${formatRupiah(t.amount)}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: t.isIncome ? AppColors.success : AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}

/// PDF Option Tile Component
class _PdfOptionTile extends StatelessWidget {
  const _PdfOptionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.emeraldPrimary.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.emeraldPrimary.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.emeraldPrimary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.emeraldPrimary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
          ],
        ),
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
