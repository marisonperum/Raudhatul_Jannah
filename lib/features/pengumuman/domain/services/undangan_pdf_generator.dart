// ============================================================================
// PENGUMUMAN — Undangan PDF Generator (Single Source of Truth from Appwrite)
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../core/constants/app_config.dart';
import '../../../../services/appwrite_service.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../entities/pengumuman_entity.dart';

class UndanganPdfGenerator {
  /// Ambil nama Ketua Majelis dari tabel struktur organisasi Appwrite (`organization_structure`).
  static Future<String> _fetchKetuaName() async {
    try {
      final tables = TablesDB(AppwriteService.client);
      final result = await tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colOrganizationStructure,
        queries: [Query.orderAsc('sorting_order'), Query.limit(50)],
      );
      for (final row in result.rows) {
        final d = row.data;
        final position = (d['position'] as String? ?? '').toLowerCase();
        if (position.contains('ketua')) {
          final name = d['name'] as String? ?? '';
          if (name.isNotEmpty) return name;
        }
      }
      if (result.rows.isNotEmpty) {
        final name = result.rows.first.data['name'] as String? ?? '';
        if (name.isNotEmpty) return name;
      }
    } catch (_) {}
    return 'Ketua Majelis Ta\'lim';
  }

  /// Ambil gambar kaligrafi Bismillah dari Appwrite Storage (`file_DB`, fileId: `6b1413d200087b83842b`).
  static Future<pw.MemoryImage?> _fetchBismillahCalligraphy() async {
    try {
      final storage = Storage(AppwriteService.client);
      final bytes = await storage.getFileView(
        bucketId: 'file_DB',
        fileId: '6b1413d200087b83842b',
      );
      return pw.MemoryImage(bytes);
    } catch (_) {
      return null;
    }
  }

  static Future<void> generateAndPrint({
    required UserEntity? user,
    required PengumumanItem invitation,
  }) async {
    final pdfBytes = await _buildPdfBytes(user: user, invitation: invitation);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: 'Undangan_${invitation.title.replaceAll(' ', '_')}.pdf',
    );
  }

  static Future<void> generateAndDownload({
    required UserEntity? user,
    required PengumumanItem invitation,
  }) async {
    final pdfBytes = await _buildPdfBytes(user: user, invitation: invitation);
    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: 'Undangan_${invitation.title.replaceAll(' ', '_')}.pdf',
    );
  }

  static Future<Uint8List> _buildPdfBytes({
    required UserEntity? user,
    required PengumumanItem invitation,
  }) async {
    final ketuaName = await _fetchKetuaName();
    final bismillahImage = await _fetchBismillahCalligraphy();

    // Load Unicode-compliant fonts via PdfGoogleFonts
    pw.Font fontRegular;
    pw.Font fontBold;
    try {
      fontRegular = await PdfGoogleFonts.plusJakartaSansRegular();
      fontBold = await PdfGoogleFonts.plusJakartaSansBold();
    } catch (_) {
      fontRegular = pw.Font.helvetica();
      fontBold = pw.Font.helveticaBold();
    }

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: fontRegular,
        bold: fontBold,
      ),
    );

    // Muat logo aplikasi dari asset
    pw.MemoryImage? logoImage;
    try {
      final byteData = await rootBundle.load('assets/images/logo_raudhatul_jannah_badge.png');
      logoImage = pw.MemoryImage(byteData.buffer.asUint8List());
    } catch (_) {}

    // Muat font Amiri Bold sebagai cadangan (fallback)
    pw.Font? arabicBoldFont;
    try {
      final amiriBoldData = await rootBundle.load('assets/fonts/Amiri-Bold.ttf');
      arabicBoldFont = pw.Font.ttf(amiriBoldData);
    } catch (_) {}

    final recipientName = user?.name ?? 'Jamaah Majelis';
    final userAddress = user?.address ?? '';
    final recipientBlock = userAddress.isNotEmpty
        ? userAddress
        : (invitation.targetBlock.isNotEmpty == true
            ? invitation.targetBlock
            : 'Perumahan Marison, Karangrejek Wonosari');

    // Tanggal Surat (Publish) vs Tanggal Acara (Event)
    final suratDateFormatted = _formatFullDate(invitation.publishDate);
    final eventDateFormatted = invitation.eventDate != null
        ? _formatDayAndDate(invitation.eventDate!)
        : _formatDayAndDate(invitation.publishDate.add(const Duration(days: 3)));

    final eventTimeFormatted = invitation.eventStartTime.isNotEmpty
        ? '${invitation.eventStartTime}${invitation.eventEndTime.isNotEmpty ? " - ${invitation.eventEndTime}" : ""}'
        : '08.00 - 10.30 WIB';

    final eventLocationFormatted = invitation.eventLocation.isNotEmpty
        ? invitation.eventLocation
        : 'Masjid Raudhatul Jannah, Perumahan Marison, Karangduwet RT 23 RW 10, Karangrejek Wonosari';

    final letterNum = invitation.letterNumber.isNotEmpty
        ? invitation.letterNumber
        : '042/MT-RJ/UND/${_romanMonths[invitation.publishDate.month - 1]}/${invitation.publishDate.year}';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // KOP SURAT RESMI
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  if (logoImage != null) ...[
                    pw.Image(logoImage, width: 52, height: 52),
                    pw.SizedBox(width: 14),
                  ],
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.Text(
                          'MAJELIS TA\'LIM RAUDHATUL JANNAH',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                            fontSize: 15,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.green800,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          'PERUMAHAN MARISON',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                            fontSize: 11.5,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.amber800,
                          ),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          'KARANGDUWET II RT 23 RW 10 KARANGREJEK WONOSARI',
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(
                            fontSize: 8,
                            color: PdfColors.grey800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 6),
              pw.Divider(color: PdfColors.green800, thickness: 2.5),
              pw.Divider(color: PdfColors.amber800, thickness: 1),
              pw.SizedBox(height: 14),

              // Bismillah
              if (bismillahImage != null) ...[
                pw.Center(
                  child: pw.Image(bismillahImage, width: 320, height: 68),
                ),
                pw.SizedBox(height: 14),
              ] else ...[
                pw.Center(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Text(
                        'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.green900,
                          font: arabicBoldFont,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'B I S M I L L A H I R R A H M A N I R R A H I M',
                        style: pw.TextStyle(
                          fontSize: 8.5,
                          letterSpacing: 2.5,
                          color: PdfColors.grey800,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 14),
              ],

              // Header Surat dengan Fixed-Width Label Alignment
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _buildAlignedRow('Nomor', letterNum),
                        pw.SizedBox(height: 3),
                        _buildAlignedRow('Lampiran', '1 Berkas'),
                        pw.SizedBox(height: 3),
                        _buildAlignedRow('Perihal', 'Undangan Resmi (${invitation.priorityLevel})'),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 10),
                  pw.Text(
                    'Wonosari, $suratDateFormatted',
                    style: const pw.TextStyle(color: PdfColors.grey800, fontSize: 10),
                  ),
                ],
              ),
              pw.SizedBox(height: 16),

              // Penerima (Kepada Yth) dengan Alignment Rapi
              pw.Text('Kepada Yth.', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10.5)),
              pw.SizedBox(height: 4),
              _buildAlignedRow('Nama', 'Bapak/Ibu/Saudara/i $recipientName', labelWidth: 70),
              pw.SizedBox(height: 3),
              _buildAlignedRow('Wilayah / Blok', recipientBlock, labelWidth: 70),
              pw.SizedBox(height: 3),
              pw.Text('di Tempat', style: const pw.TextStyle(fontSize: 10)),
              pw.SizedBox(height: 14),

              // Salam Pembuka
              pw.Text('Assalamu\'alaikum Warahmatullahi Wabarakatuh,', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10.5)),
              pw.SizedBox(height: 8),
              pw.Text(
                'Segala puji dan syukur kita panjatkan ke hadirat Allah SWT atas segala nikmat iman, islam, dan kesehatan. Sholawat serta salam semoga senantiasa tercurah limpahkan kepada junjungan kita Nabi Besar Muhammad SAW, beserta keluarga, sahabat, dan para pengikutnya hingga akhir zaman.',
                textAlign: pw.TextAlign.justify,
                style: const pw.TextStyle(fontSize: 10, height: 1.3),
              ),
              pw.SizedBox(height: 12),

              // Detail Acara Resmi (Perfect Table/Row Alignment)
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.amber50,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                  border: pw.Border.all(color: PdfColors.amber300, width: 1.2),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      invitation.title,
                      style: pw.TextStyle(
                        fontSize: 12.5,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.brown900,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    _buildAlignedRow('Hari, Tanggal', eventDateFormatted, labelWidth: 85),
                    pw.SizedBox(height: 4),
                    _buildAlignedRow('Waktu', eventTimeFormatted, labelWidth: 85),
                    pw.SizedBox(height: 4),
                    _buildAlignedRow('Tempat', eventLocationFormatted, labelWidth: 85),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      invitation.content,
                      style: const pw.TextStyle(fontSize: 10, height: 1.3),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),

              // Paragraf Penutup
              pw.Text(
                'Demikian surat undangan ini kami sampaikan. Mengingat pentingnya acara tersebut, kehadiran Bapak/Ibu/Saudara/i sekalian sangat kami nantikan demi menjalin silaturahmi serta mendapatkan keberkahan majelis ilmu.',
                textAlign: pw.TextAlign.justify,
                style: const pw.TextStyle(fontSize: 10, height: 1.3),
              ),
              pw.SizedBox(height: 8),
              pw.Text('Wabillahi taufiq wal hidayah,'),
              pw.Text('Wassalamu\'alaikum Warahmatullahi Wabarakatuh.'),
              pw.Spacer(),

              // Tanda Tangan (Ketua Majelis)
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Text('Pengurus Majelis Ta\'lim Raudhatul Jannah', style: const pw.TextStyle(fontSize: 10)),
                      pw.SizedBox(height: 3),
                      pw.Text('Ketua Majelis', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10.5)),
                      pw.SizedBox(height: 44),
                      pw.Text(
                        ketuaName,
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          decoration: pw.TextDecoration.underline,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  /// Helper untuk Aligned Row dengan Tanda Titik Dua (:) Sejajar Presisi
  static pw.Widget _buildAlignedRow(String label, String value, {double labelWidth = 65}) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: labelWidth,
          child: pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
        ),
        pw.SizedBox(
          width: 12,
          child: pw.Text(':', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
        ),
        pw.Flexible(
          child: pw.Text(value, style: const pw.TextStyle(fontSize: 10)),
        ),
      ],
    );
  }

  static const List<String> _romanMonths = [
    'I', 'II', 'III', 'IV', 'V', 'VI',
    'VII', 'VIII', 'IX', 'X', 'XI', 'XII',
  ];

  static const List<String> _days = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
  ];

  static const List<String> _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  static String _formatFullDate(DateTime date) {
    final local = date.toLocal();
    return '${local.day} ${_months[local.month - 1]} ${local.year}';
  }

  static String _formatDayAndDate(DateTime date) {
    final local = date.toLocal();
    final dayName = _days[local.weekday - 1];
    return '$dayName, ${local.day} ${_months[local.month - 1]} ${local.year}';
  }
}
