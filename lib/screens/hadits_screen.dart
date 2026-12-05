// ============================================================================
// PUSTAKA HADITS SCREEN — Daftar Lengkap Pustaka Hadits Islami
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../features/auth/domain/entities/user_entity.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/hadits/domain/entities/hadits_entity.dart';
import '../features/hadits/providers/hadits_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/nav_helper.dart';

class HaditsScreen extends ConsumerStatefulWidget {
  const HaditsScreen({super.key});

  @override
  ConsumerState<HaditsScreen> createState() => _HaditsScreenState();
}

class _HaditsScreenState extends ConsumerState<HaditsScreen> {
  String _searchQuery = '';
  final _searchController = TextEditingController();

  // Koleksi hadits bawaan lokal sebagai fallback/pelengkap awal
  static final List<HaditsItem> _defaultHaditsList = [
    HaditsItem(
      id: 'local_1',
      arabic: 'خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ',
      translation:
          '"Sebaik-baik kalian adalah orang yang mempelajari Al-Qur\'an dan mengajarkannya."',
      narrator: 'HR. Bukhari No. 5027',
      createdAt: DateTime(2026, 1, 1),
    ),
    HaditsItem(
      id: 'local_2',
      arabic: 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ',
      translation:
          '"Sesungguhnya setiap amalan tergantung pada niatnya."',
      narrator: 'HR. Bukhari No. 1',
      createdAt: DateTime(2026, 1, 1),
    ),
    HaditsItem(
      id: 'local_3',
      arabic: 'الطَّهُورُ شَطْرُ الإِيمَانِ',
      translation:
          '"Kesucian dan kebersihan itu adalah sebagian dari iman."',
      narrator: 'HR. Muslim No. 223',
      createdAt: DateTime(2026, 1, 1),
    ),
    HaditsItem(
      id: 'local_4',
      arabic:
          'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ',
      translation:
          '"Barangsiapa beriman kepada Allah dan hari akhir, hendaklah berkata baik atau diam."',
      narrator: 'HR. Bukhari No. 6018',
      createdAt: DateTime(2026, 1, 1),
    ),
    HaditsItem(
      id: 'local_5',
      arabic:
          'مَنْ سَلَكَ طَرِيقًا يَلْتَمِسُ فِيهِ عِلْمًا سَهَّلَ اللَّهُ لَهُ بِهِ طَرِيقًا إِلَى الْجَنَّةِ',
      translation:
          '"Barangsiapa menempuh jalan untuk menuntut ilmu, Allah mudahkan baginya jalan menuju Surga."',
      narrator: 'HR. Muslim No. 2699',
      createdAt: DateTime(2026, 1, 1),
    ),
    HaditsItem(
      id: 'local_6',
      arabic: 'إِنَّمَا بُعِثْتُ لأُتَمِّمَ صَالِحَ الأَخْلاَقِ',
      translation:
          '"Sesungguhnya aku diutus untuk menyempurnakan akhlak yang mulia."',
      narrator: 'HR. Tirmidzi No. 1987',
      createdAt: DateTime(2026, 1, 1),
    ),
    HaditsItem(
      id: 'local_7',
      arabic: 'الْمُسْلِمُ أَخُو الْمُسْلِمِ لاَ يَظْلِمُهُ وَلاَ يَخْذُلُهُ',
      translation:
          '"Seorang muslim adalah saudara bagi muslim lainnya, tidak boleh menzalimi dan menelantarkannya."',
      narrator: 'HR. Muslim No. 2564',
      createdAt: DateTime(2026, 1, 1),
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _copyHadits(HaditsItem item) {
    final textToCopy =
        '${item.arabic}\n\n${item.translation}\n(${item.narrator})\n\n— Majelis Ta\'lim Raudhatul Jannah';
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
    final user = ref.watch(authStateProvider).valueOrNull;
    final canManage = user != null &&
        (user.role == UserRole.pengurus ||
            user.role == UserRole.ketua ||
            user.role == UserRole.superAdmin);

    final haditsAsync = ref.watch(haditsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Pustaka Hadits',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => smartBack(context),
        ),
        actions: [
          if (canManage)
            IconButton(
              icon: const Icon(Icons.add_circle_outline_rounded,
                  color: AppColors.emeraldPrimary),
              tooltip: 'Tambah Hadits Baru',
              onPressed: () => context.push('/hadits-form'),
            ),
        ],
      ),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/hadits-form'),
              backgroundColor: AppColors.emeraldPrimary,
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: Text(
                'Tambah Hadits',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            )
          : null,
      body: Column(
        children: [
          // Search box
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
              decoration: InputDecoration(
                hintText: 'Cari hadits (terjemahan / perawi)...',
                prefixIcon: const Icon(Icons.search_rounded,
                    color: AppColors.emeraldPrimary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppColors.emeraldPrimary.withValues(alpha: 0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),

          Expanded(
            child: haditsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.emeraldPrimary),
              ),
              error: (err, stack) {
                // Jika error (misal koleksi belum ada di Appwrite), tampilkan koleksi default lokal
                return _buildHaditsListView(_defaultHaditsList);
              },
              data: (remoteList) {
                // Gabungkan remote hadits dari Appwrite dengan default lokal (tanpa duplikat)
                final combined = <HaditsItem>[...remoteList];
                for (final local in _defaultHaditsList) {
                  if (!combined.any((item) =>
                      item.narrator.toLowerCase() ==
                      local.narrator.toLowerCase())) {
                    combined.add(local);
                  }
                }
                return _buildHaditsListView(combined);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHaditsListView(List<HaditsItem> allItems) {
    final filtered = _searchQuery.isEmpty
        ? allItems
        : allItems.where((h) {
            final q = _searchQuery.toLowerCase();
            return h.translation.toLowerCase().contains(q) ||
                h.narrator.toLowerCase().contains(q) ||
                h.arabic.contains(q);
          }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'Tidak ada hadits yang sesuai pencarian.',
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(haditsListProvider),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final item = filtered[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.emeraldDark, AppColors.emeraldPrimary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.goldLuxury.withValues(alpha: 0.6),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.goldLuxury.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          item.narrator,
                          style: GoogleFonts.plusJakartaSans(
                            color: AppColors.goldSoft,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => _copyHadits(item),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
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
                  const SizedBox(height: 12),
                  Text(
                    item.arabic,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.amiri(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.translation,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white70,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
