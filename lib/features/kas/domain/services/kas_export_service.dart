// ============================================================================
// KAS EXPORT SERVICE — Premium Islamic Executive PDF & Excel Generation
// ============================================================================
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../entities/cash_entity.dart';

enum KasExportPeriod { bulanIni, bulanKemarin, tahunIni, custom }

class KasExportService {
  KasExportService._();

  static const PdfColor emeraldPrimary = PdfColor.fromInt(0x063D36);
  static const PdfColor emeraldLight = PdfColor.fromInt(0xECFDF5);
  static const PdfColor goldLuxury = PdfColor.fromInt(0xD97706);
  static const PdfColor goldLight = PdfColor.fromInt(0xFEF3C7);
  static const PdfColor darkText = PdfColor.fromInt(0x0F172A);
  static const PdfColor lightBg = PdfColor.fromInt(0xF8FAFC);

  static String periodLabel(KasExportPeriod period, DateTime? startDate, DateTime? endDate) {
    final now = DateTime.now();
    switch (period) {
      case KasExportPeriod.bulanIni:
        return DateFormat('MMMM yyyy', 'id_ID').format(now);
      case KasExportPeriod.bulanKemarin:
        final prev = DateTime(now.year, now.month - 1, 1);
        return DateFormat('MMMM yyyy', 'id_ID').format(prev);
      case KasExportPeriod.tahunIni:
        return 'Tahun ${now.year}';
      case KasExportPeriod.custom:
        if (startDate != null && endDate != null) {
          return '${DateFormat('dd MMM yyyy', 'id_ID').format(startDate)} s.d. ${DateFormat('dd MMM yyyy', 'id_ID').format(endDate)}';
        }
        return 'Rentang Kustom';
    }
  }

  static List<CashTransaction> filterTransactions(
    List<CashTransaction> transactions,
    KasExportPeriod period,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    final now = DateTime.now();
    return transactions.where((t) {
      final date = t.transactionDate.toLocal();
      switch (period) {
        case KasExportPeriod.bulanIni:
          return date.year == now.year && date.month == now.month;
        case KasExportPeriod.bulanKemarin:
          final prevMonth = DateTime(now.year, now.month - 1);
          return date.year == prevMonth.year && date.month == prevMonth.month;
        case KasExportPeriod.tahunIni:
          return date.year == now.year;
        case KasExportPeriod.custom:
          if (startDate == null || endDate == null) return true;
          final s = DateTime(startDate.year, startDate.month, startDate.day);
          final e = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);
          return date.isAfter(s.subtract(const Duration(seconds: 1))) &&
              date.isBefore(e.add(const Duration(seconds: 1)));
      }
    }).toList();
  }

  /// Generate and preview professional Islamic Executive PDF Report with Pemasukan (Left) and Pengeluaran (Right)
  static Future<void> exportPdf({
    required List<CashTransaction> transactions,
    required KasExportPeriod period,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final filtered = filterTransactions(transactions, period, startDate, endDate);
    final periodName = periodLabel(period, startDate, endDate);

    double totalIncome = filtered.where((t) => t.isIncome).fold(0, (s, t) => s + t.amount);
    double totalExpense = filtered.where((t) => !t.isIncome).fold(0, (s, t) => s + t.amount);
    double netBalance = totalIncome - totalExpense;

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
                        'Laporan Keuangan & Arus Kas',
                        style: pw.TextStyle(font: fontBold, fontSize: 18, color: emeraldPrimary),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                        decoration: pw.BoxDecoration(
                          color: emeraldLight,
                          borderRadius: pw.BorderRadius.circular(5),
                        ),
                        child: pw.Text(
                          'Periode: $periodName',
                          style: pw.TextStyle(font: fontBold, fontSize: 9.5, color: emeraldPrimary),
                        ),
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
                    pw.Text('STATUS AUDIT', style: pw.TextStyle(font: fontBold, fontSize: 7.5, color: goldLuxury)),
                    pw.SizedBox(height: 2),
                    pw.Text('VERIFIED & SAH', style: pw.TextStyle(font: fontBold, fontSize: 9.5, color: emeraldPrimary)),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Divider(color: goldLuxury, thickness: 1.5),
          pw.SizedBox(height: 14),

          // Summary Cards (Pemasukan, Pengeluaran, Saldo)
          pw.Row(
            children: [
              _buildPdfSummaryCard('Total Pemasukan', currencyFormat.format(totalIncome), emeraldPrimary, emeraldLight, fontRegular, fontBold),
              pw.SizedBox(width: 10),
              _buildPdfSummaryCard('Total Pengeluaran', currencyFormat.format(totalExpense), const PdfColor.fromInt(0xC2410C), const PdfColor.fromInt(0xFFEDD5), fontRegular, fontBold),
              pw.SizedBox(width: 10),
              _buildPdfSummaryCard('Saldo Bersih', currencyFormat.format(netBalance), const PdfColor.fromInt(0x1E40AF), const PdfColor.fromInt(0xDBEAFE), fontRegular, fontBold),
            ],
          ),
          pw.SizedBox(height: 18),

          // Transactions Table Header
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Rincian Buku Kas (Pemasukan di Kiri, Pengeluaran di Kanan)',
                style: pw.TextStyle(font: fontBold, fontSize: 12, color: darkText),
              ),
              pw.Text(
                'Total: ${filtered.length} Transaksi',
                style: pw.TextStyle(font: fontRegular, fontSize: 10, color: PdfColors.grey700),
              ),
            ],
          ),
          pw.SizedBox(height: 6),

          // Custom Table with Pemasukan (Left) and Pengeluaran (Right) & Total Row
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            columnWidths: {
              0: const pw.FixedColumnWidth(25),
              1: const pw.FixedColumnWidth(65),
              2: const pw.FlexColumnWidth(3),
              3: const pw.FixedColumnWidth(75),
              4: const pw.FixedColumnWidth(75),
              5: const pw.FixedColumnWidth(65),
            },
            children: [
              // Header Row
              pw.TableRow(
                decoration: const pw.BoxDecoration(
                  color: emeraldPrimary,
                ),
                children: [
                  _buildTableHeaderCell('No', fontBold),
                  _buildTableHeaderCell('Tanggal', fontBold),
                  _buildTableHeaderCell('Uraian / Keterangan', fontBold),
                  _buildTableHeaderCell('Pemasukan', fontBold),
                  _buildTableHeaderCell('Pengeluaran', fontBold),
                  _buildTableHeaderCell('Status', fontBold),
                ],
              ),
              // Data Rows
              ...List.generate(filtered.length, (index) {
                final t = filtered[index];
                final amountStr = currencyFormat.format(t.amount);
                final isEven = index % 2 == 0;
                return pw.TableRow(
                  decoration: pw.BoxDecoration(
                    color: isEven ? PdfColors.white : lightBg,
                  ),
                  children: [
                    _buildTableCell('${index + 1}', fontRegular, align: pw.TextAlign.center),
                    _buildTableCell(DateFormat('dd/MM/yyyy').format(t.transactionDate.toLocal()), fontRegular),
                    _buildTableCell(t.description, fontRegular),
                    _buildTableCell(t.isIncome ? amountStr : '-', fontRegular, align: pw.TextAlign.right, color: emeraldPrimary), // Pemasukan di kiri
                    _buildTableCell(t.isIncome ? '-' : amountStr, fontRegular, align: pw.TextAlign.right, color: const PdfColor.fromInt(0xC2410C)), // Pengeluaran di kanan
                    _buildTableCell(CashTransaction.labelOfStatus(t.verificationStatus), fontRegular, align: pw.TextAlign.center),
                  ],
                );
              }),
              // Total Row
              pw.TableRow(
                decoration: const pw.BoxDecoration(
                  color: emeraldLight,
                ),
                children: [
                  _buildTableCell('', fontBold),
                  _buildTableCell('', fontBold),
                  _buildTableCell('TOTAL KESELURUHAN', fontBold),
                  _buildTableCell(currencyFormat.format(totalIncome), fontBold, align: pw.TextAlign.right, color: emeraldPrimary),
                  _buildTableCell(currencyFormat.format(totalExpense), fontBold, align: pw.TextAlign.right, color: const PdfColor.fromInt(0xC2410C)),
                  _buildTableCell('', fontBold),
                ],
              ),
            ],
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
                    '"Barangsiapa yang menafkahkan hartanya di jalan Allah, kelak akan dibalas dengan balasan yang berlipat ganda." (QS. Al-Baqarah: 261)',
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
                  pw.Text('Bendahara Majelis', style: pw.TextStyle(font: fontBold, fontSize: 9.5, color: emeraldPrimary)),
                  pw.SizedBox(height: 36),
                  pw.Text('( Tim Keuangan & Bendahara )', style: pw.TextStyle(font: fontBold, fontSize: 9.5, color: darkText)),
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
      name: 'Laporan_Kas_Majelis_${periodName.replaceAll(' ', '_')}.pdf',
    );
  }

  static pw.Widget _buildTableHeaderCell(String text, pw.Font fontBold) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 7),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: fontBold, fontSize: 8.5, color: PdfColors.white),
      ),
    );
  }

  static pw.Widget _buildTableCell(
    String text,
    pw.Font font, {
    pw.TextAlign align = pw.TextAlign.left,
    PdfColor? color,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          font: font,
          fontSize: 8,
          color: color ?? darkText,
        ),
      ),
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

  /// Generate and share Excel / CSV spreadsheet file
  static Future<void> exportExcel({
    required List<CashTransaction> transactions,
    required KasExportPeriod period,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final filtered = filterTransactions(transactions, period, startDate, endDate);
    final periodName = periodLabel(period, startDate, endDate);

    final buffer = StringBuffer();
    buffer.writeln('LAPORAN KEUANGAN & ARUS KAS MAJELIS TA\'LIM RAUDHATUL JANNAH');
    buffer.writeln('Periode: "$periodName"');
    buffer.writeln('Tanggal Cetak: "${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}"');
    buffer.writeln('');
    buffer.writeln('No;Tanggal;Uraian / Keterangan;Pemasukan (Kiri);Pengeluaran (Kanan);Status;Pencatat');

    for (int i = 0; i < filtered.length; i++) {
      final t = filtered[i];
      final dateStr = DateFormat('dd/MM/yyyy').format(t.transactionDate.toLocal());
      final desc = t.description.replaceAll(';', ',');
      final incomeStr = t.isIncome ? t.amount.toStringAsFixed(0) : '';
      final expenseStr = t.isIncome ? '' : t.amount.toStringAsFixed(0);
      final status = CashTransaction.labelOfStatus(t.verificationStatus);
      buffer.writeln('${i + 1};$dateStr;"$desc";$incomeStr;$expenseStr;$status;${t.createdBy}');
    }

    double totalIncome = filtered.where((t) => t.isIncome).fold(0, (s, t) => s + t.amount);
    double totalExpense = filtered.where((t) => !t.isIncome).fold(0, (s, t) => s + t.amount);
    double netBalance = totalIncome - totalExpense;

    buffer.writeln('');
    buffer.writeln('Total Pemasukan;;;${totalIncome.toStringAsFixed(0)};;;');
    buffer.writeln('Total Pengeluaran;;;;${totalExpense.toStringAsFixed(0)};;');
    buffer.writeln('Saldo Bersih;;;;${netBalance.toStringAsFixed(0)};;');

    final bytes = utf8.encode(buffer.toString());
    await Printing.sharePdf(
      bytes: Uint8List.fromList(bytes),
      filename: 'Laporan_Kas_Majelis_${periodName.replaceAll(' ', '_')}.csv',
    );
  }
}
