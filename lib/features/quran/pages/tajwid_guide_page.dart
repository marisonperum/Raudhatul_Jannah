import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../theme/app_theme.dart';

class TajwidGuidePage extends StatelessWidget {
  const TajwidGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Map<String, dynamic>> rules = [
      {
        'title': 'Ghunnah Musyaddadah',
        'color': Colors.green.shade700,
        'cara': 'Dengung 2 harakat pada Nun (ن) dan Mim (م) bertasydid.',
        'contoh': 'إِنَّ , أَمَّا',
      },
      {
        'title': 'Qalqalah',
        'color': Colors.blue.shade700,
        'desc': 'Pantulan suara huruf qalqalah mati/sukun: ب, ج, د, ط, ق.',
        'cara': 'Dipantulkan dengan suara yang kuat saat disukun.',
        'contoh': 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ',
      },
      {
        'title': 'Ikhfa Hakiqi',
        'color': Colors.orange.shade800,
        'desc': 'Menyamarkan bunyi Nun mati (نْ) atau Tanwin (ً ٍ ٌ) bertemu huruf ikhfa.',
        'cara': 'Dibaca samar dengan dengung sepanjang 2 harakat.',
        'contoh': 'مِنْ قَبْلِ',
      },
      {
        'title': 'Idgham Bighunnah',
        'color': Colors.purple.shade700,
        'desc': 'Memasukkan Nun mati/tanwin ke huruf ي, ن, م, و disertai dengung.',
        'cara': 'Memasukkan suara ke huruf berikutnya sambil berdengung.',
        'contoh': 'مَنْ يَعْمَلْ',
      },
      {
        'title': 'Iqlab',
        'color': Colors.red.shade700,
        'desc': 'Mengubah bunyi Nun mati/tanwin bertemu Ba (ب) menjadi suara Mim (م).',
        'cara': 'Disertai dengung rapat bibir.',
        'contoh': 'مِنْ بَعْدِ',
      },
      {
        'title': 'Mad Thabi\'i & Mad Lainnya',
        'color': Colors.brown.shade700,
        'desc': 'Memanjangkan bacaan karena huruf mad (ا, و, ي).',
        'cara': 'Dipanjangkan 2 harakat (atau lebih untuk mad lazim/wajib).',
        'contoh': 'قَالُوا , رَبِّ العَالَمِينَ',
      },
    ];

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: Text('Panduan & Legenda Tajwid', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.emeraldPrimary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.emeraldPrimary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.emeraldPrimary.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Catatan Integritas Teks Al-Qur\'an',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.emeraldPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Untuk menjaga kemurnian dan keakuratan bacaan Mushaf Utsmani tanpa ada kesalahan pewarnaan berbasis nomor ayat, teks Al-Qur\'an ditampilkan dengan standar tulisan bersih berharakat lengkap. Panduan di bawah ini adalah Legenda Standar Internasional Hukum Tajwid.',
                    style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Legenda Warna Hukum Tajwid',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 12),
            ...rules.map((r) => Card(
                  elevation: 1,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: r['color'] as Color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r['title'] as String,
                                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                r['desc'] as String,
                                style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Cara Baca: ${r['cara']}',
                                style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.emeraldPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Contoh: ${r['contoh']}',
                                style: GoogleFonts.amiri(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.goldLuxury),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
