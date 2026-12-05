// ============================================================================
// DASHBOARD — SECTION: HADITS HARIAN (Footer Card Islami Elegan)
// Hadits berganti otomatis setiap hari + Fitur Salin/Bagikan & Pustaka Appwrite.
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../features/hadits/providers/hadits_providers.dart';
import '../../theme/app_theme.dart';

class HaditsModel {
  final String arabic;
  final String translation;
  final String narrator;

  const HaditsModel({
    required this.arabic,
    required this.translation,
    required this.narrator,
  });
}

class DashboardHaditsCard extends ConsumerStatefulWidget {
  const DashboardHaditsCard({super.key});

  static const List<HaditsModel> _localHaditsList = [
    HaditsModel(
      arabic: 'خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ',
      translation:
          '"Sebaik-baik kalian adalah orang yang mempelajari Al-Qur\'an dan mengajarkannya."',
      narrator: 'HR. Bukhari No. 5027',
    ),
    HaditsModel(
      arabic: 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ',
      translation: '"Sesungguhnya setiap amalan tergantung pada niatnya."',
      narrator: 'HR. Bukhari No. 1',
    ),
    HaditsModel(
      arabic: 'الطَّهُورُ شَطْرُ الإِيمَانِ',
      translation: '"Kesucian dan kebersihan itu adalah sebagian dari iman."',
      narrator: 'HR. Muslim No. 223',
    ),
    HaditsModel(
      arabic: 'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ',
      translation:
          '"Barangsiapa beriman kepada Allah dan hari akhir, hendaklah berkata baik atau diam."',
      narrator: 'HR. Bukhari No. 6018',
    ),
    HaditsModel(
      arabic:
          'مَنْ سَلَكَ طَرِيقًا يَلْتَمِسُ فِيهِ عِلْمًا سَهَّلَ اللَّهُ لَهُ بِهِ طَرِيقًا إِلَى الْجَنَّةِ',
      translation:
          '"Barangsiapa menempuh jalan untuk menuntut ilmu, Allah mudahkan baginya jalan menuju Surga."',
      narrator: 'HR. Muslim No. 2699',
    ),
    HaditsModel(
      arabic: 'إِنَّمَا بُعِثْتُ لأُتَمِّمَ صَالِحَ الأَخْلاَقِ',
      translation:
          '"Sesungguhnya aku diutus untuk menyempurnakan akhlak yang mulia."',
      narrator: 'HR. Tirmidzi No. 1987',
    ),
    HaditsModel(
      arabic: 'الْمُسْلِمُ أَخُو الْمُسْلِمِ لاَ يَظْلِمُهُ وَلاَ يَخْذُلُهُ',
      translation:
          '"Seorang muslim adalah saudara bagi muslim lainnya, tidak boleh menzalimi dan menelantarkannya."',
      narrator: 'HR. Muslim No. 2564',
    ),
  ];

  @override
  ConsumerState<DashboardHaditsCard> createState() => _DashboardHaditsCardState();
}

class _DashboardHaditsCardState extends ConsumerState<DashboardHaditsCard> {
  int _manualOffset = 0;

  void _nextHadits(int totalItems) {
    setState(() {
      _manualOffset = (_manualOffset + 1) % totalItems;
    });
  }

  void _copyHadits(String arabic, String translation, String narrator) {
    final textToCopy =
        '$arabic\n\n$translation\n($narrator)\n\n— Majelis Ta\'lim Raudhatul Jannah';
    Clipboard.setData(ClipboardData(text: textToCopy));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.goldLuxury),
            const SizedBox(width: 10),
            Text(
              'Hadits berhasil disalin ke papan klip',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.emeraldDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final haditsAsync = ref.watch(haditsListProvider);

    // Gabungkan data remote Appwrite dengan data lokal jika ada
    final List<HaditsModel> availableList = haditsAsync.maybeWhen(
      data: (remoteList) {
        if (remoteList.isEmpty) return DashboardHaditsCard._localHaditsList;
        final combined = remoteList
            .map((h) => HaditsModel(
                  arabic: h.arabic,
                  translation: h.translation,
                  narrator: h.narrator,
                ))
            .toList();

        // Tambahkan hadits lokal yang belum ada di remote
        for (final local in DashboardHaditsCard._localHaditsList) {
          if (!combined.any((item) =>
              item.narrator.toLowerCase() == local.narrator.toLowerCase())) {
            combined.add(local);
          }
        }
        return combined;
      },
      orElse: () => DashboardHaditsCard._localHaditsList,
    );

    final dayOfYear = DateTime.now()
        .difference(DateTime(DateTime.now().year, 1, 1))
        .inDays;
    final index = (dayOfYear + _manualOffset) % availableList.length;
    final current = availableList[index];

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.emeraldDark, AppColors.emeraldPrimary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.goldLuxury,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.emeraldDark.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _nextHadits(availableList.length),
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () => context.push('/hadits'),
                      borderRadius: BorderRadius.circular(10),
                      child: Row(
                        children: [
                          const Icon(Icons.auto_awesome_rounded,
                              color: AppColors.goldLuxury, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            'HADITS HARIAN',
                            style: GoogleFonts.plusJakartaSans(
                              color: AppColors.goldSoft,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right_rounded,
                              color: AppColors.goldLuxury, size: 14),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        InkWell(
                          onTap: () => context.push('/hadits'),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.menu_book_rounded,
                                    color: AppColors.goldSoft, size: 12),
                                const SizedBox(width: 4),
                                Text(
                                  'Pustaka',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: AppColors.goldSoft,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => _copyHadits(
                            current.arabic,
                            current.translation,
                            current.narrator,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.copy_rounded,
                                    color: AppColors.goldSoft, size: 12),
                                const SizedBox(width: 4),
                                Text(
                                  'Salin',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: AppColors.goldSoft,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Teks Arab
                Text(
                  current.arabic,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.amiri(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 10),
                // Terjemahan Bahasa Indonesia
                Text(
                  current.translation,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    fontStyle: FontStyle.italic,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.goldLuxury.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        current.narrator,
                        style: GoogleFonts.plusJakartaSans(
                          color: AppColors.goldSoft,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
