// ============================================================================
// DONATION EXPORT SERVICE — Premium Islamic Executive PDF & Excel Generation
// ============================================================================
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../entities/donation_entities.dart';

enum DonationExportPeriod { bulanIni, bulanKemarin, tahunIni, custom }

class DonationExportService {
  DonationExportService._();

  static const PdfColor emeraldPrimary = PdfColor.fromInt(0x063D36);
  static const PdfColor emeraldLight = PdfColor.fromInt(0xECFDF5);
  static const PdfColor goldLuxury = PdfColor.fromInt(0xD97706);
  static const PdfColor goldLight = PdfColor.fromInt(0xFEF3C7);
  static const PdfColor darkText = PdfColor.fromInt(0x0F172A);
  static const PdfColor lightBg = PdfColor.fromInt(0xF8FAFC);

  static String periodLabel(DonationExportPeriod period, DateTime? startDate, DateTime? endDate) {
    final now = DateTime.now();
    switch (period) {
      case DonationExportPeriod.bulanIni:
        return DateFormat('MMMM yyyy', 'id_ID').format(now);
      case DonationExportPeriod.bulanKemarin:
        final prev = DateTime(now.year, now.month - 1, 1);
        return DateFormat('MMMM yyyy', 'id_ID').format(prev);
      case DonationExportPeriod.tahunIni:
        return 'Tahun ${now.year}';
      case DonationExportPeriod.custom:
        if (startDate != null && endDate != null) {
          return '${DateFormat('dd MMM yyyy', 'id_ID').format(startDate)} s.d. ${DateFormat('dd MMM yyyy', 'id_ID').format(endDate)}';
        }
        return 'Rentang Kustom';
    }
  }

  static List<Donation> filterDonations(
    List<Donation> donations,
    DonationExportPeriod period,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    final now = DateTime.now();
    return donations.where((d) {
      final date = d.donationDate.toLocal();
      switch (period) {
        case DonationExportPeriod.bulanIni:
          return date.year == now.year && date.month == now.month;
        case DonationExportPeriod.bulanKemarin:
          final prevMonth = DateTime(now.year, now.month - 1);
          return date.year == prevMonth.year && date.month == prevMonth.month;
        case DonationExportPeriod.tahunIni:
          return date.year == now.year;
        case DonationExportPeriod.custom:
          if (startDate == null || endDate == null) return true;
          final s = DateTime(startDate.year, startDate.month, startDate.day);
          final e = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);
          return date.isAfter(s.subtract(const Duration(seconds: 1))) &&
              date.isBefore(e.add(const Duration(seconds: 1)));
      }
    }).toList();
  }

  /// Generate and preview professional Islamic Executive PDF Donation Report with Logo
  static Future<void> exportPdf({
    required DonationProgram program,
    required List<Donation> donations,
    required DonationExportPeriod period,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final filtered = filterDonations(donations, period, startDate, endDate);
    final periodName = periodLabel(period, startDate, endDate);

    double totalCollected = filtered.where((d) => d.isVerified).fold(0, (s, d) => s + d.amount);
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    final pdf = pw.Document();

    pw.Font fontRegular;
    pw.Font fontBold;
    try {
      fontRegular = await PdfGoogleFonts.plusJakartaSansRegular();
      fontBold = await PdfGoogleFonts.plusJakartaSansBold();
    } catch (_) {
      fontRegular = pw.Font.helvetica();
      fontBold = pw.Font.helveticaBold();
    }

    // Load Logo asset
    pw.MemoryImage? logoImage;
    try {
      final data = await rootBundle.load('assets/images/logo_raudhatul_jannah_badge.png');
      logoImage = pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {}

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          // Decorative Top Bar
          pw.Container(
            height: 6,
            decoration: pw.BoxDecoration(
              color: emeraldPrimary,
              borderRadius: pw.BorderRadius.circular(3),
            ),
          ),
          pw.SizedBox(height: 14),

          // Header Kop Majelis — With Logo & Islamic Layout
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  if (logoImage != null) ...[
                    pw.Image(logoImage, width: 42, height: 42),
                    pw.SizedBox(width: 12),
                  ],
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'MAJELIS TA\'LIM RAUDHATUL JANNAH',
                        style: pw.TextStyle(font: fontBold, fontSize: 12, color: goldLuxury, letterSpacing: 0.5),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'Laporan Donasi & Infaq Program',
                        style: pw.TextStyle(font: fontBold, fontSize: 18, color: emeraldPrimary),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        'Program: ${program.title}',
                        style: pw.TextStyle(font: fontBold, fontSize: 10.5, color: darkText),
                      ),
                    ],
                  ),
                ],
              ),
              pw.Container(
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  color: lightBg,
                  border: pw.Border.all(color: goldLuxury, width: 1.2),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('TARGET DANA', style: pw.TextStyle(font: fontBold, fontSize: 7.5, color: goldLuxury)),
                    pw.SizedBox(height: 2),
                    pw.Text(currencyFormat.format(program.targetAmount), style: pw.TextStyle(font: fontBold, fontSize: 9.5, color: emeraldPrimary)),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Divider(color: goldLuxury, thickness: 1.5),
          pw.SizedBox(height: 14),

          // Summary Cards
          pw.Row(
            children: [
              _buildPdfSummaryCard('Target Program', currencyFormat.format(program.targetAmount), const PdfColor.fromInt(0x1E40AF), const PdfColor.fromInt(0xDBEAFE), fontRegular, fontBold),
              pw.SizedBox(width: 10),
              _buildPdfSummaryCard('Terkumpul (Periode)', currencyFormat.format(totalCollected), emeraldPrimary, emeraldLight, fontRegular, fontBold),
              pw.SizedBox(width: 10),
              _buildPdfSummaryCard('Total Donatur', '${filtered.length} Orang', goldLuxury, goldLight, fontRegular, fontBold),
            ],
          ),
          pw.SizedBox(height: 18),

          // Donations Table Header
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Daftar Donatur & Kontribusi',
                style: pw.TextStyle(font: fontBold, fontSize: 12, color: darkText),
              ),
              pw.Text(
                'Periode: $periodName',
                style: pw.TextStyle(font: fontRegular, fontSize: 10, color: PdfColors.grey700),
              ),
            ],
          ),
          pw.SizedBox(height: 6),

          // Table
          pw.Table.fromTextArray(
            headerStyle: pw.TextStyle(font: fontBold, fontSize: 9, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(
              color: emeraldPrimary,
              borderRadius: pw.BorderRadius.vertical(top: pw.Radius.circular(6)),
            ),
            cellStyle: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: darkText),
            cellAlignment: pw.Alignment.centerLeft,
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            rowDecoration: const pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey200, width: 0.5)),
            ),
            headers: ['No', 'Tanggal', 'Nama Donatur', 'Jumlah (Rp)', 'Status', 'Catatan'],
            data: List.generate(filtered.length, (index) {
              final d = filtered[index];
              return [
                '${index + 1}',
                DateFormat('dd/MM/yyyy').format(d.donationDate.toLocal()),
                d.isAnonymous ? 'Hamba Allah (Anonim)' : d.donorName,
                currencyFormat.format(d.amount),
                Donation.labelOfStatus(d.status),
                d.note.isEmpty ? '-' : d.note,
              ];
            }),
          ),
          pw.SizedBox(height: 16),

          // Islamic Quote / Footer Note
          pw.Container(
            padding: const pw.EdgeInsets.all(9),
            decoration: pw.BoxDecoration(
              color: goldLight,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: goldLuxury, width: 0.8),
            ),
            child: pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Text(
                    '"Perumpamaan orang-orang yang menafkahkan hartanya di jalan Allah adalah seperti sebutir benih yang menumbuhkan tujuh bulir..." (QS. Al-Baqarah: 261)',
                    style: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: const PdfColor.fromInt(0x78350F), fontStyle: pw.FontStyle.italic),
                    textAlign: pw.TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 20),

          // Footer Signatures
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Mengetahui,', style: pw.TextStyle(font: fontRegular, fontSize: 9.5, color: PdfColors.grey700)),
                  pw.Text('Ketua Majelis Ta\'lim', style: pw.TextStyle(font: fontBold, fontSize: 9.5, color: emeraldPrimary)),
                  pw.SizedBox(height: 36),
                  pw.Text('( Ustadzah Hj. Khadijah, Lc. )', style: pw.TextStyle(font: fontBold, fontSize: 9.5, color: darkText)),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Dibuat oleh,', style: pw.TextStyle(font: fontRegular, fontSize: 9.5, color: PdfColors.grey700)),
                  pw.Text('Tim Pengurus Donasi', style: pw.TextStyle(font: fontBold, fontSize: 9.5, color: emeraldPrimary)),
                  pw.SizedBox(height: 36),
                  pw.Text('( Bendahara & Kesekretariatan )', style: pw.TextStyle(font: fontBold, fontSize: 9.5, color: darkText)),
                ],
              ),
            ],
          ),
        ],
        footer: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Majelis Ta\'lim Raudhatul Jannah • Dicetak: ${DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(DateTime.now())}',
              style: pw.TextStyle(font: fontRegular, fontSize: 8, color: PdfColors.grey600),
            ),
            pw.Text(
              'Halaman ${context.pageNumber} dari ${context.pagesCount}',
              style: pw.TextStyle(font: fontRegular, fontSize: 8, color: PdfColors.grey600),
            ),
          ],
        ),
      ),
    );

    final bytes = await pdf.save();
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => bytes,
      name: 'Laporan_Donasi_${program.title.replaceAll(' ', '_')}.pdf',
    );
  }

  static pw.Widget _buildPdfSummaryCard(
    String title,
    String value,
    PdfColor textColor,
    PdfColor bgColor,
    pw.Font fontRegular,
    pw.Font fontBold,
  ) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(9),
        decoration: pw.BoxDecoration(
          color: bgColor,
          borderRadius: pw.BorderRadius.circular(8),
          border: pw.Border.all(color: textColor, width: 1),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(title, style: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: textColor)),
            pw.SizedBox(height: 3),
            pw.Text(value, style: pw.TextStyle(font: fontBold, fontSize: 10.5, color: textColor)),
          ],
        ),
      ),
    );
  }

  /// Generate and share Excel / CSV spreadsheet file for donations
  static Future<void> exportExcel({
    required DonationProgram program,
    required List<Donation> donations,
    required DonationExportPeriod period,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final filtered = filterDonations(donations, period, startDate, endDate);
    final periodName = periodLabel(period, startDate, endDate);

    final buffer = StringBuffer();
    buffer.writeln('LAPORAN DONASI & INFAQ — "${program.title}"');
    buffer.writeln('Majelis Ta\'lim Raudhatul Jannah');
    buffer.writeln('Periode: "$periodName"');
    buffer.writeln('Tanggal Cetak: "${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}"');
    buffer.writeln('');
    buffer.writeln('No;Tanggal;Nama Donatur;Jumlah (Rp);Status;Catatan');

    for (int i = 0; i < filtered.length; i++) {
      final d = filtered[i];
      final dateStr = DateFormat('dd/MM/yyyy').format(d.donationDate.toLocal());
      final donor = d.isAnonymous ? 'Hamba Allah (Anonim)' : d.donorName.replaceAll(';', ',');
      final amount = d.amount.toStringAsFixed(0);
      final status = Donation.labelOfStatus(d.status);
      final note = d.note.replaceAll(';', ',');
      buffer.writeln('${i + 1};$dateStr;"$donor";$amount;$status;"$note"');
    }

    double totalCollected = filtered.where((d) => d.isVerified).fold(0, (s, d) => s + d.amount);

    buffer.writeln('');
    buffer.writeln('Total Terkumpul (Periode);;;${totalCollected.toStringAsFixed(0)};;');
    buffer.writeln('Target Program;;;${program.targetAmount.toStringAsFixed(0)};;');

    final bytes = utf8.encode(buffer.toString());
    await Printing.sharePdf(
      bytes: Uint8List.fromList(bytes),
      filename: 'Laporan_Donasi_${program.title.replaceAll(' ', '_')}.csv',
    );
  }
}
