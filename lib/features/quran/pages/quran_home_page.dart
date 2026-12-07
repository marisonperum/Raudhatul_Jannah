import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/quran_providers.dart';
import '../domain/entities/quran_entity.dart';
import '../data/datasources/quran_data.dart';
import '../../../../theme/app_theme.dart';

class QuranHomePage extends ConsumerStatefulWidget {
  const QuranHomePage({super.key});

  @override
  ConsumerState<QuranHomePage> createState() => _QuranHomePageState();
}

class _QuranHomePageState extends ConsumerState<QuranHomePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _quickJumpController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _quickJumpController.dispose();
    super.dispose();
  }

  void _executeQuickJump(BuildContext context, [String? preset]) {
    final text = preset ?? _quickJumpController.text.trim();
    if (preset != null) {
      _quickJumpController.text = preset;
    }
    if (text.isEmpty) return;
    final repo = ref.read(quranRepositoryProvider);
    final result = repo.parseQuickJump(text);
    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Format Quick Jump tidak valid. Contoh: 2, 2:255, atau 2:30-100')),
      );
      return;
    }
    context.push('/quran/surah?surah=${result.surahNumber}&start=${result.startVerse ?? 1}&end=${result.endVerse ?? 0}');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final List<SurahEntity> surahs = ref.watch(surahsProvider);
    final String searchQuery = ref.watch(quranSearchQueryProvider);
    final lastReadAsync = ref.watch(lastReadGlobalProvider);
    final bookmarksAsync = ref.watch(bookmarksProvider);
    final favoritesAsync = ref.watch(favoriteSurahsProvider);
    final repo = ref.watch(quranRepositoryProvider);

    final filteredSurahs = surahs.where((s) {
      if (searchQuery.isEmpty) return true;
      final q = searchQuery.toLowerCase();
      return s.nameLatin.toLowerCase().contains(q) ||
          s.translation.toLowerCase().contains(q) ||
          s.number.toString() == q ||
          s.nameArabic.contains(q);
    }).toList();

    const popularSurahNumbers = [36, 18, 55, 67, 56]; // Yasin, Al-Kahf, Ar-Rahman, Al-Mulk, Al-Waqiah

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : const Color(0xFFF8FAF9),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            // Standardized Clean SliverAppBar with expandedHeight 175px and preferredSize 54px to eliminate 1.5px overflow
            SliverAppBar(
              expandedHeight: 175.0,
              floating: true,
              pinned: true,
              backgroundColor: AppColors.emeraldPrimary,
              foregroundColor: Colors.white,
              elevation: 2,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                onPressed: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  } else {
                    context.go('/dashboard');
                  }
                },
              ),
              title: Text(
                'Al-Qur\'an Digital',
                style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 20),
                  tooltip: 'Panduan Tajwid',
                  onPressed: () => context.push('/quran/tajwid-guide'),
                ),
                IconButton(
                  icon: const Icon(Icons.info_outline_rounded, color: Colors.white, size: 20),
                  tooltip: 'Tentang Al-Qur\'an',
                  onPressed: () => context.push('/quran/about'),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.emeraldPrimary, AppColors.emeraldDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -20,
                        top: -20,
                        child: Icon(
                          Icons.mosque_rounded,
                          size: 130,
                          color: Colors.white.withValues(alpha: 0.04),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(106),
                child: Column(
                  children: [
                    // Lanjutkan Membaca Card
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: lastReadAsync.when(
                        data: (lastRead) {
                          int progressPercent = 0;
                          if (lastRead != null) {
                            final s = repo.getSurah(lastRead.surahNumber);
                            if (s != null && s.totalVerses > 0) {
                              progressPercent = ((lastRead.verseNumber / s.totalVerses) * 100).clamp(1, 100).toInt();
                            }
                          }

                          return InkWell(
                            onTap: () {
                              if (lastRead != null) {
                                context.push('/quran/surah?surah=${lastRead.surahNumber}&start=${lastRead.verseNumber}');
                              } else {
                                context.push('/quran/surah?surah=1&start=1');
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: AppColors.goldLuxury,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.bookmark_rounded, color: Colors.white, size: 14),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '📍 Lanjutkan Membaca',
                                          style: GoogleFonts.poppins(fontSize: 9, color: AppColors.goldSoft, fontWeight: FontWeight.w600),
                                        ),
                                        Text(
                                          lastRead != null ? '${lastRead.surahName} • Ayat ${lastRead.verseNumber}' : 'Mulai Membaca Al-Qur\'an',
                                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w700),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (lastRead != null) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      '$progressPercent% selesai',
                                      style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.goldSoft, fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                  const SizedBox(width: 4),
                                  const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 12),
                                ],
                              ),
                            ),
                          );
                        },
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ),
                    // TabBar
                    Container(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      child: TabBar(
                        controller: _tabController,
                        isScrollable: false,
                        labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13),
                        unselectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 13),
                        labelColor: AppColors.goldLuxury,
                        unselectedLabelColor: isDark ? Colors.white60 : AppColors.textSecondary,
                        indicatorColor: AppColors.goldLuxury,
                        indicatorWeight: 3.5,
                        tabs: const [
                          Tab(text: 'Surah'),
                          Tab(text: 'Juz'),
                          Tab(text: 'Favorit'),
                          Tab(text: 'Bookmark'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ];
        },
        body: Column(
          children: [
            // Quick Jump & Search Section
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              color: isDark ? AppColors.darkBg : const Color(0xFFF8FAF9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.bolt_rounded, color: AppColors.goldLuxury, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '⚡ Lompat Cepat',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 11, color: AppColors.goldLuxury),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Quick Jump Bar + Quick Chips
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _quickJumpController,
                          onSubmitted: (_) => _executeQuickJump(context),
                          decoration: InputDecoration(
                            hintText: 'Cth: 2:255, 36 (Surah:Ayat)',
                            hintStyle: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.goldLuxury, width: 1.5)),
                            filled: true,
                            fillColor: isDark ? AppColors.darkCard : Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton(
                        onPressed: () => _executeQuickJump(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.emeraldPrimary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(40, 40),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 1,
                        ),
                        child: const Icon(Icons.arrow_forward_rounded, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Quick Jump Chips for Elder-friendly fast access
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Text('Pintasan: ', style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                        _buildQuickChip(context, '2:255'),
                        _buildQuickChip(context, '2:30-100'),
                        _buildQuickChip(context, '18:1-10'),
                        _buildQuickChip(context, '36'),
                        _buildQuickChip(context, '67'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    onChanged: (val) => ref.read(quranSearchQueryProvider.notifier).state = val,
                    decoration: InputDecoration(
                      hintText: 'Cari surah, arti, nomor, atau juz...',
                      hintStyle: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary),
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.emeraldPrimary, size: 18),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 16),
                              onPressed: () {
                                _searchController.clear();
                                ref.read(quranSearchQueryProvider.notifier).state = '';
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.emeraldPrimary, width: 1.5)),
                      filled: true,
                      fillColor: isDark ? AppColors.darkCard : Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // Tab Bar Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // TAB 1: Daftar Surah (Redesigned to match Premium Mushaf Digital Juz Card style)
                  Consumer(
                    builder: (context, ref, _) {
                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: filteredSurahs.length,
                        itemBuilder: (context, index) {
                          final surah = filteredSurahs[index];
                          final favorites = favoritesAsync.valueOrNull ?? [];
                          final isFav = favorites.contains(surah.number);
                          final isPopular = popularSurahNumbers.contains(surah.number);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [AppColors.emeraldPrimary, AppColors.emeraldDark],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isPopular ? AppColors.goldLuxury : AppColors.goldLuxury.withValues(alpha: 0.35),
                                width: isPopular ? 1.4 : 1.0,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.emeraldPrimary.withValues(alpha: 0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(18),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () => context.push('/quran/surah?surah=${surah.number}'),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                  child: Row(
                                    children: [
                                      // Islamic Badge Number (e.g. 1)
                                      Container(
                                        width: 50,
                                        height: 50,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(14),
                                          border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.6), width: 1.2),
                                        ),
                                        child: Text(
                                          '${surah.number}',
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      // Surah Details
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    surah.nameLatin,
                                                    style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                if (isPopular)
                                                  Container(
                                                    margin: const EdgeInsets.only(left: 4),
                                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: AppColors.goldLuxury,
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: Text(
                                                      '⭐ Pilihan',
                                                      style: GoogleFonts.plusJakartaSans(fontSize: 9.5, fontWeight: FontWeight.w800, color: Colors.white),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${surah.translation} • ${surah.totalVerses} Ayat • ${surah.revelationPlace} • Juz ${surah.juzStart}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: Colors.white70, fontWeight: FontWeight.w500),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      // Arabic Name & Favorite Icon
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            surah.nameArabic,
                                            style: GoogleFonts.amiri(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 26,
                                              color: Colors.white,
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () => ref.read(favoriteSurahsProvider.notifier).toggle(surah.number),
                                            child: Padding(
                                              padding: const EdgeInsets.all(4),
                                              child: Icon(
                                                isFav ? Icons.star_rounded : Icons.star_outline_rounded,
                                                color: isFav ? AppColors.goldLuxury : Colors.white60,
                                                size: 20,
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
                        },
                      );
                    },
                  ),

                  // TAB 2: Daftar Juz (1-30) - Simplified & Elegant Single Card
                  ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: 30,
                    itemBuilder: (context, index) {
                      final juzList = QuranData.getAllJuzMetadata();
                      final juz = juzList[index];
                      final isJuzAmma = juz.juzNumber == 30;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.emeraldPrimary, AppColors.emeraldDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isJuzAmma ? AppColors.goldLuxury : AppColors.goldLuxury.withValues(alpha: 0.3),
                            width: isJuzAmma ? 1.4 : 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => context.push('/quran/surah?juz=${juz.juzNumber}'),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              child: Row(
                                children: [
                                  // Juz Number Badge
                                  Container(
                                    width: 54,
                                    padding: const EdgeInsets.symmetric(vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.6), width: 1.2),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'JUZ',
                                          style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.goldSoft, letterSpacing: 0.8),
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          '${juz.juzNumber}',
                                          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  // Mulai & Sampai Info (Single Clean Row)
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text('MULAI', style: GoogleFonts.poppins(fontSize: 9, color: AppColors.goldSoft, fontWeight: FontWeight.w700)),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${juz.startSurahName} : ${juz.startVerseNumber}',
                                                style: GoogleFonts.poppins(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w700),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(Icons.arrow_forward_rounded, color: AppColors.goldSoft, size: 16),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text('SELESAI', style: GoogleFonts.poppins(fontSize: 9, color: AppColors.goldSoft, fontWeight: FontWeight.w700)),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${juz.endSurahName} : ${juz.endVerseNumber}',
                                                style: GoogleFonts.poppins(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w700),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isJuzAmma) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppColors.goldLuxury,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '⭐ Amma',
                                        style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  // TAB 3: Surah Favorit (Friendly Islamic Empty State)
                  favoritesAsync.when(
                    data: (favs) {
                      if (favs.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(color: AppColors.goldLuxury.withValues(alpha: 0.12), shape: BoxShape.circle),
                                  child: const Icon(Icons.star_outline_rounded, size: 56, color: AppColors.goldLuxury),
                                ),
                                const SizedBox(height: 16),
                                Text('Belum Ada Surah Favorit', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16)),
                                const SizedBox(height: 6),
                                Text('Tandai surah pilihan dengan mengetuk ikon bintang pada daftar surah.', textAlign: TextAlign.center, style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary, fontSize: 13)),
                              ],
                            ),
                          ),
                        );
                      }
                      final favSurahs = surahs.where((s) => favs.contains(s.number)).toList();
                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                        itemCount: favSurahs.length,
                        itemBuilder: (context, index) {
                          final surah = favSurahs[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.darkCard : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.grey.withValues(alpha: 0.12)),
                              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6, offset: const Offset(0, 2))],
                            ),
                            child: ListTile(
                              onTap: () => context.push('/quran/surah?surah=${surah.number}'),
                              leading: Container(
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: AppColors.goldLuxury.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                                child: Text(surah.number.toString(), style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: AppColors.goldLuxury)),
                              ),
                              title: Text(surah.nameLatin, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15)),
                              subtitle: Text('${surah.translation} • ${surah.totalVerses} Ayat', style: GoogleFonts.plusJakartaSans(fontSize: 11)),
                              trailing: IconButton(
                                icon: const Icon(Icons.star_rounded, color: AppColors.goldLuxury),
                                onPressed: () => ref.read(favoriteSurahsProvider.notifier).toggle(surah.number),
                              ),
                            ),
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (_, __) => const Center(child: Text('Gagal memuat favorit')),
                  ),

                  // TAB 4: Bookmark (Friendly Islamic Empty State)
                  bookmarksAsync.when(
                    data: (bookmarks) {
                      if (bookmarks.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(color: AppColors.emeraldPrimary.withValues(alpha: 0.12), shape: BoxShape.circle),
                                  child: const Icon(Icons.bookmark_border_rounded, size: 56, color: AppColors.emeraldPrimary),
                                ),
                                const SizedBox(height: 16),
                                Text('Belum Ada Bookmark Ayat', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16)),
                                const SizedBox(height: 6),
                                Text('Simpan ayat penting dengan mengetuk ikon bookmark pada halaman pembacaan surah.', textAlign: TextAlign.center, style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary, fontSize: 13)),
                              ],
                            ),
                          ),
                        );
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                        itemCount: bookmarks.length,
                        itemBuilder: (context, index) {
                          final b = bookmarks[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.darkCard : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.grey.withValues(alpha: 0.12)),
                              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6, offset: const Offset(0, 2))],
                            ),
                            child: ListTile(
                              onTap: () => context.push('/quran/surah?surah=${b.surahNumber}&start=${b.startVerse}'),
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: AppColors.emeraldPrimary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                                child: const Icon(Icons.bookmark_rounded, color: AppColors.emeraldPrimary, size: 20),
                              ),
                              title: Text('${b.surahName} (Ayat ${b.displayRange})', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 14)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (b.note.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text('Catatan: ${b.note}', style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600)),
                                  ],
                                  const SizedBox(height: 2),
                                  Text('Disimpan: ${b.createdAt.toLocal().toString().split('.').first}', style: GoogleFonts.plusJakartaSans(fontSize: 10, color: Colors.grey)),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 20),
                                onPressed: () => ref.read(bookmarksProvider.notifier).removeBookmark(b.surahNumber, b.startVerse),
                              ),
                            ),
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (_, __) => const Center(child: Text('Gagal memuat bookmark')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickChip(BuildContext context, String preset) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: ActionChip(
        label: Text(preset, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.emeraldPrimary)),
        backgroundColor: AppColors.emeraldPrimary.withValues(alpha: 0.1),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        onPressed: () => _executeQuickJump(context, preset),
      ),
    );
  }
}
