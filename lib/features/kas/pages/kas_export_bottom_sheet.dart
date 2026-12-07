// ============================================================================
// KAS EXPORT BOTTOM SHEET — Premium PDF & Excel Report Center
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../theme/app_theme.dart';
import '../data/repositories/cash_repository_impl.dart';
import '../domain/entities/cash_entity.dart';
import '../domain/services/kas_export_service.dart';

class KasExportBottomSheet extends StatefulWidget {
  final List<CashTransaction> transactions;

  const KasExportBottomSheet({super.key, required this.transactions});

  static void show(BuildContext context, List<CashTransaction> transactions) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => KasExportBottomSheet(transactions: transactions),
    );
  }

  @override
  State<KasExportBottomSheet> createState() => _KasExportBottomSheetState();
}

class _KasExportBottomSheetState extends State<KasExportBottomSheet> {
  KasExportPeriod _selectedPeriod = KasExportPeriod.bulanIni;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isExporting = false;

  Future<void> _pickDateRange(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : DateTimeRange(
              start: DateTime.now().subtract(const Duration(days: 30)),
              end: DateTime.now(),
            ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.emeraldPrimary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
        _selectedPeriod = KasExportPeriod.custom;
      });
    }
  }

  Future<void> _handleExport({required bool isPdf}) async {
    if (_selectedPeriod == KasExportPeriod.custom && (_startDate == null || _endDate == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih rentang tanggal kustom terlebih dahulu.')),
      );
      return;
    }

    setState(() => _isExporting = true);
    HapticFeedback.mediumImpact();

    try {
      List<CashTransaction> listToExport = widget.transactions;
      if (listToExport.isEmpty) {
        try {
          listToExport = await CashRepositoryImpl().getTransactions();
        } catch (_) {}
      }

      if (isPdf) {
        await KasExportService.exportPdf(
          transactions: listToExport,
          period: _selectedPeriod,
          startDate: _startDate,
          endDate: _endDate,
        );
      } else {
        await KasExportService.exportExcel(
          transactions: listToExport,
          period: _selectedPeriod,
          startDate: _startDate,
          endDate: _endDate,
        );
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white),
                const SizedBox(width: 10),
                Text(
                  isPdf ? '✅ Laporan PDF berhasil diexport' : '✅ Laporan Excel/CSV berhasil diexport',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            backgroundColor: AppColors.emeraldPrimary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Gagal export laporan: $e'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCard = isDark ? const Color(0xFF1E293B) : Colors.white;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 20),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 25,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Title
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.emeraldPrimary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.file_download_rounded, color: AppColors.emeraldPrimary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Export Laporan Keuangan',
                      style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Pilih periode dan format dokumen laporan kas majelis',
                      style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Period Options Header
          Text(
            '1. PILIH PERIODE LAPORAN',
            style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.emeraldPrimary, letterSpacing: 0.5),
          ),
          const SizedBox(height: 10),

          // Period Selection Cards
          Row(
            children: [
              Expanded(
                child: _PeriodCard(
                  title: 'Bulan Ini',
                  subtitle: DateFormat('MMMM yyyy', 'id_ID').format(DateTime.now()),
                  icon: Icons.calendar_today_rounded,
                  isSelected: _selectedPeriod == KasExportPeriod.bulanIni,
                  onTap: () => setState(() => _selectedPeriod = KasExportPeriod.bulanIni),
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PeriodCard(
                  title: 'Bulan Kemarin',
                  subtitle: DateFormat('MMMM yyyy', 'id_ID').format(DateTime(DateTime.now().year, DateTime.now().month - 1, 1)),
                  icon: Icons.history_rounded,
                  isSelected: _selectedPeriod == KasExportPeriod.bulanKemarin,
                  onTap: () => setState(() => _selectedPeriod = KasExportPeriod.bulanKemarin),
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _PeriodCard(
                  title: 'Tahun Ini',
                  subtitle: 'Tahun ${DateTime.now().year}',
                  icon: Icons.date_range_rounded,
                  isSelected: _selectedPeriod == KasExportPeriod.tahunIni,
                  onTap: () => setState(() => _selectedPeriod = KasExportPeriod.tahunIni),
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PeriodCard(
                  title: 'Pilih Tanggal',
                  subtitle: _selectedPeriod == KasExportPeriod.custom && _startDate != null && _endDate != null
                      ? '${DateFormat('dd/MM').format(_startDate!)} - ${DateFormat('dd/MM').format(_endDate!)}'
                      : 'Kustom Range',
                  icon: Icons.date_range_outlined,
                  isSelected: _selectedPeriod == KasExportPeriod.custom,
                  onTap: () => _pickDateRange(context),
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Format Options Header
          Text(
            '2. PILIH FORMAT EXPORT',
            style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.emeraldPrimary, letterSpacing: 0.5),
          ),
          const SizedBox(height: 10),

          // Action Buttons (PDF & Excel)
          SizedBox(
            height: 50,
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isExporting ? null : () => _handleExport(isPdf: true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emeraldPrimary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 3,
                    ),
                    icon: _isExporting
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.picture_as_pdf_rounded, size: 20),
                    label: Text(
                      'Export PDF',
                      style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isExporting ? null : () => _handleExport(isPdf: false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? Colors.white : AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.emeraldPrimary, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.table_chart_rounded, size: 20, color: AppColors.emeraldPrimary),
                    label: Text(
                      'Export Excel',
                      style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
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

class _PeriodCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDark;

  const _PeriodCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.emeraldPrimary.withValues(alpha: isDark ? 0.25 : 0.1)
              : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.emeraldPrimary : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? AppColors.emeraldPrimary : AppColors.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? AppColors.emeraldPrimary : (isDark ? Colors.white : AppColors.textPrimary),
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
