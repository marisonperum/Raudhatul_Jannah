// ============================================================================
// PENGUMUMAN — Undangan PDF Generator (Kop Surat Resmi & Tanda Tangan Dinamis)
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
        queries: [Query.limit(50)],
      );
      for (final row in result.rows) {
        final d = row.data;
        final position = (d['position'] as String? ?? '').toLowerCase();
        if (position.contains('ketua')) {
          final name = d['name'] as String? ?? '';
          if (name.isNotEmpty) return name;
        }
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
    final pdf = pw.Document();

    // Muat logo aplikasi dari asset
    pw.MemoryImage? logoImage;
    try {
      final byteData = await rootBundle.load('assets/images/logo_raudhatul_jannah_badge.png');
      logoImage = pw.MemoryImage(byteData.buffer.asUint8List());
    } catch (_) {}

    // Muat font Amiri Bold sebagai cadangan (fallback) bila storage offline
    pw.Font? arabicBoldFont;
    try {
      final amiriBoldData = await rootBundle.load('assets/fonts/Amiri-Bold.ttf');
      arabicBoldFont = pw.Font.ttf(amiriBoldData);
    } catch (_) {}

    final recipientName = user?.name ?? 'Jamaah Majelis';
    final userAddress = user?.address ?? '';
    final recipientBlock = userAddress.isNotEmpty
        ? 'Alamat / Blok: $userAddress'
        : (invitation.targetBlok?.isNotEmpty == true
            ? 'Wilayah / Blok: ${invitation.targetBlok}'
            : 'Warga Majelis Ta\'lim');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // ==============================================================
              // KOP SURAT RESMI (Sesuai Referensi & Logo Aplikasi)
              // ==============================================================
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
              pw.SizedBox(height: 16),

              // Bismillah — Mengambil langsung dari Appwrite Storage (`file_DB` / `6b1413d200087b83842b`)
              if (bismillahImage != null) ...[
                pw.Center(
                  child: pw.Image(bismillahImage, width: 340, height: 72),
                ),
                pw.SizedBox(height: 16),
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
                pw.SizedBox(height: 16),
              ],

              // Nomor Surat & Tanggal (Wonosari, Gunungkidul)
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Nomor : 042/MT-RJ/UND/${invitation.id.substring(0, 4).toUpperCase()}'),
                      pw.Text('Lampiran : 1 Berkas'),
                      pw.Text('Perihal : Undangan Resmi Majelis'),
                    ],
                  ),
                  pw.Text(
                    'Wonosari, ${_formatDate(invitation.publishDate)}',
                    style: const pw.TextStyle(color: PdfColors.grey800),
                  ),
                ],
              ),
              pw.SizedBox(height: 20),

              // Penerima (Kepada Yth)
              pw.Text('Kepada Yth.'),
              pw.SizedBox(height: 3),
              pw.Text(
                'Bapak/Ibu/Saudara/i $recipientName',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
              ),
              pw.Text(
                recipientBlock,
                style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
              ),
              pw.Text('di Tempat'),
              pw.SizedBox(height: 18),

              // Salam Pembuka
              pw.Text('Assalamu\'alaikum Warahmatullahi Wabarakatuh,'),
              pw.SizedBox(height: 10),
              pw.Text(
                'Segala puji dan syukur kita panjatkan ke hadirat Allah SWT atas segala nikmat iman, islam, dan kesehatan. Sholawat serta salam semoga senantiasa tercurah limpahkan kepada junjungan kita Nabi Besar Muhammad SAW, beserta keluarga, sahabat, dan para pengikutnya hingga akhir zaman.',
                textAlign: pw.TextAlign.justify,
                style: const pw.TextStyle(fontSize: 10.5, height: 1.3),
              ),
              pw.SizedBox(height: 14),

              // Kotak Detail Undangan
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(14),
                decoration: pw.BoxDecoration(
                  color: PdfColors.teal50,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                  border: pw.Border.all(color: PdfColors.teal200, width: 1.2),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      invitation.title,
                      style: pw.TextStyle(
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.teal900,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      invitation.content,
                      style: const pw.TextStyle(fontSize: 10.5, height: 1.35),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 16),

              // Paragraf Penutup
              pw.Text(
                'Demikian surat undangan ini kami sampaikan. Mengingat pentingnya acara tersebut, kehadiran Bapak/Ibu/Saudara/i sekalian sangat kami nantikan demi menjalin silaturahmi serta mendapatkan keberkahan majelis ilmu.',
                textAlign: pw.TextAlign.justify,
                style: const pw.TextStyle(fontSize: 10.5, height: 1.3),
              ),
              pw.SizedBox(height: 10),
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
                      pw.Text('Pengurus Majelis Ta\'lim Raudhatul Jannah'),
                      pw.SizedBox(height: 4),
                      pw.Text('Ketua Majelis'),
                      pw.SizedBox(height: 50),
                      pw.Text(
                        ketuaName,
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          decoration: pw.TextDecoration.underline,
                          fontSize: 12,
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

  static String _formatDate(DateTime date) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    final local = date.toLocal();
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }
}
