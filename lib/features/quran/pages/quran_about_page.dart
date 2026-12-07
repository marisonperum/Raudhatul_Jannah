import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/datasources/quran_data.dart';
import '../../../../theme/app_theme.dart';

class QuranAboutPage extends StatelessWidget {
  const QuranAboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : const Color(0xFFF8FAF9),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Text('Tentang Al-Qur\'an Digital', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 17, color: Colors.white)),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.emeraldPrimary, AppColors.emeraldDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: Container(
            color: AppColors.goldLuxury.withValues(alpha: 0.6),
            height: 2,
          ),
        ),
        foregroundColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.25),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Premium Islamic Banner Card (Centered perfectly)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.emeraldPrimary, AppColors.emeraldDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.5), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.emeraldPrimary.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    right: -20,
                    bottom: -20,
                    child: Icon(
                      Icons.mosque_rounded,
                      size: 130,
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.6)),
                        ),
                        child: const Icon(Icons.menu_book_rounded, size: 40, color: AppColors.goldSoft),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Modul Al-Qur\'an Digital Warga',
                        style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Majelis Ta\'lim Raudhatul Jannah',
                        style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.goldSoft, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Dataset Versioning Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.35), width: 1.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_rounded, color: AppColors.emeraldPrimary, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Transparansi & Dataset Versioning',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.emeraldPrimary),
                      ),
                    ],
                  ),
                  const Divider(height: 24, thickness: 1),
                  _buildInfoRow('Versi Dataset', QuranDatasetInfo.version, textColor),
                  _buildInfoRow('Jumlah Surah', '${QuranDatasetInfo.totalSurahs} Surah (Lengkap 1-114)', textColor),
                  _buildInfoRow('Jumlah Juz', '${QuranDatasetInfo.totalJuz} Juz (Lengkap 1-30)', textColor),
                  _buildInfoRow('Font Mushaf', QuranDatasetInfo.fontStandard, textColor),
                  _buildInfoRow('Standar Tajwid', QuranDatasetInfo.tajwidStandard, textColor),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Read-Only & Integrity Guarantee Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.5), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.security_rounded, color: AppColors.goldLuxury, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Jaminan Integritas & Read-Only',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.goldLuxury),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Teks Al-Qur\'an Digital ini bersifat permanen dan sepenuhnya read-only. Tidak ada fitur ubah, hapus, atau tambah ayat pada role apa pun (termasuk Super Admin), untuk menjamin kemurnian mushaf.',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: isDark ? Colors.white70 : AppColors.textSecondary, height: 1.6),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 12.5, color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 12.5, color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}
