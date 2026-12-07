import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/quran_providers.dart';
import '../domain/entities/quran_entity.dart';
import '../../../../theme/app_theme.dart';

class SurahDetailPage extends ConsumerStatefulWidget {
  final int? surahNumber;
  final int? juzNumber;
  final int initialVerse;
  final int endVerse;

  const SurahDetailPage({
    super.key,
    this.surahNumber,
    this.juzNumber,
    this.initialVerse = 1,
    this.endVerse = 0,
  });

  @override
  ConsumerState<SurahDetailPage> createState() => _SurahDetailPageState();
}

class _SurahDetailPageState extends ConsumerState<SurahDetailPage> {
  bool _elderMode = false; // Mode Lansia
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Auto scroll to initialVerse if > 1 using precise index calculation
      if (widget.initialVerse > 1) {
        Future.delayed(const Duration(milliseconds: 350), () {
          final repo = ref.read(quranRepositoryProvider);
          List<MapEntry<SurahEntity, List<AyatEntity>>> sections = [];
          if (widget.juzNumber != null) {
            sections = repo.getVersesForJuz(widget.juzNumber!);
          } else if (widget.surahNumber != null) {
            final surah = repo.getSurah(widget.surahNumber!);
            if (surah != null) {
              final verses = surah.verses.where((v) => v.numberInSurah >= 1).toList();
              sections = [MapEntry(surah, verses)];
            }
          }

          int targetIndex = 0;
          for (final entry in sections) {
            targetIndex++; // Surah Header item
            for (final ayat in entry.value) {
              if (ayat.numberInSurah == widget.initialVerse) {
                break;
              }
              targetIndex++;
            }
            if (targetIndex > 0) break;
          }

          if (_scrollController.hasClients) {
            final estimatedOffset = (targetIndex * 175.0).clamp(0.0, _scrollController.position.maxScrollExtent);
            _scrollController.animateTo(
              estimatedOffset,
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
            );
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _showSettingsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final settingsAsync = ref.watch(quranSettingsProvider);
            final settings = settingsAsync.valueOrNull ?? const QuranSettingsEntity();
            final currentThemeMode = ref.watch(quranThemeModeProvider);

            return Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Pengaturan & Kenyamanan Membaca', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),

                  // Theme Mode Selector (Light, Dark, Sepia)
                  Text('Tema Bacaan:', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildThemeButton(ref, 'Terang', 'light', currentThemeMode == 'light', Colors.white, AppColors.textPrimary),
                      const SizedBox(width: 8),
                      _buildThemeButton(ref, 'Sepia (Krem)', 'sepia', currentThemeMode == 'sepia', const Color(0xFFFBF8F1), const Color(0xFF3E2723)),
                      const SizedBox(width: 8),
                      _buildThemeButton(ref, 'Gelap', 'dark', currentThemeMode == 'dark', const Color(0xFF142220), Colors.white),
                    ],
                  ),
                  const Divider(height: 24),

                  // Font Size Quick Control A- / A+
                  Row(
                    children: [
                      Text('Ukuran Font Arab:', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
                      const Spacer(),
                      OutlinedButton(
                        onPressed: () {
                          if (settings.arabicFontSize > 20) {
                            ref.read(quranSettingsProvider.notifier).updateSettings(settings.copyWith(arabicFontSize: settings.arabicFontSize - 2));
                          }
                        },
                        child: const Text('A-', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('${settings.arabicFontSize.toInt()}', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          if (settings.arabicFontSize < 48) {
                            ref.read(quranSettingsProvider.notifier).updateSettings(settings.copyWith(arabicFontSize: settings.arabicFontSize + 2));
                          }
                        },
                        child: const Text('A+', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Slider(
                    value: settings.arabicFontSize,
                    min: 20.0,
                    max: 48.0,
                    divisions: 14,
                    activeColor: AppColors.emeraldPrimary,
                    onChanged: (val) {
                      ref.read(quranSettingsProvider.notifier).updateSettings(settings.copyWith(arabicFontSize: val));
                    },
                  ),
                  const Divider(height: 24),

                  // Mode Lansia (Elder Mode)
                  SwitchListTile(
                    title: Text('🧓 Mode Lansia (Ramah Lansia)', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: AppColors.emeraldPrimary)),
                    subtitle: const Text('Memperbesar font Arab & Terjemahan serta memperlebar jarak ayat'),
                    value: _elderMode,
                    activeColor: AppColors.emeraldPrimary,
                    onChanged: (val) {
                      setState(() {
                        _elderMode = val;
                      });
                      if (val) {
                        ref.read(quranSettingsProvider.notifier).updateSettings(settings.copyWith(arabicFontSize: 38.0, translationFontSize: 18.0));
                      } else {
                        ref.read(quranSettingsProvider.notifier).updateSettings(settings.copyWith(arabicFontSize: 28.0, translationFontSize: 14.0));
                      }
                    },
                  ),
                  const Divider(height: 24),

                  SwitchListTile(
                    title: Text('Tampilkan Terjemahan', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    value: settings.showTranslation,
                    activeColor: AppColors.emeraldPrimary,
                    onChanged: (val) {
                      ref.read(quranSettingsProvider.notifier).updateSettings(settings.copyWith(showTranslation: val));
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildThemeButton(WidgetRef ref, String label, String modeValue, bool isSelected, Color bg, Color fg) {
    return Expanded(
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: isSelected ? AppColors.emeraldPrimary : bg,
          foregroundColor: isSelected ? Colors.white : fg,
          side: BorderSide(color: isSelected ? AppColors.emeraldPrimary : Colors.grey.shade400),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () {
          ref.read(quranThemeModeProvider.notifier).state = modeValue;
          setState(() {});
        },
        child: Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700)),
      ),
    );
  }

  void _showBookmarkDialog(BuildContext context, SurahEntity surah, int verseNum) {
    final noteController = TextEditingController();
    int endVerseNum = verseNum;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Bookmark Ayat / Rentang', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Surah: ${surah.nameLatin}', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('Ayat Mulai: $verseNum'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('Sampai Ayat (opsional rentang): '),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 80,
                      child: TextField(
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: '$verseNum',
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (val) {
                          endVerseNum = int.tryParse(val) ?? verseNum;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Bookmark (opsional)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldPrimary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                onPressed: () {
                  final bookmark = BookmarkQuranEntity(
                    surahNumber: surah.number,
                    surahName: surah.nameLatin,
                    startVerse: verseNum,
                    endVerse: endVerseNum > verseNum ? endVerseNum : null,
                    note: noteController.text.trim(),
                    createdAt: DateTime.now(),
                  );
                  ref.read(bookmarksProvider.notifier).addBookmark(bookmark);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Berhasil menyimpan bookmark ayat!')),
                  );
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentThemeMode = ref.watch(quranThemeModeProvider); // 'light', 'dark', 'sepia'
    final repo = ref.watch(quranRepositoryProvider);
    final settingsAsync = ref.watch(quranSettingsProvider);
    final settings = settingsAsync.valueOrNull ?? const QuranSettingsEntity();

    Color pageBg = isDark ? AppColors.darkBg : const Color(0xFFF8FAF9);
    Color cardBg = isDark ? AppColors.darkCard : Colors.white;
    Color textColor = isDark ? Colors.white : AppColors.textPrimary;
    bool usingDark = isDark;

    if (currentThemeMode == 'sepia') {
      pageBg = const Color(0xFFFBF8F1);
      cardBg = const Color(0xFFF5EEDC);
      textColor = const Color(0xFF3E2723);
      usingDark = false;
    } else if (currentThemeMode == 'dark') {
      pageBg = AppColors.darkBg;
      cardBg = AppColors.darkCard;
      textColor = Colors.white;
      usingDark = true;
    }

    List<MapEntry<SurahEntity, List<AyatEntity>>> sections = [];
    String appBarTitle = 'Al-Qur\'an Digital';
    String appBarSubtitle = 'Standar Mushaf Utsmani';

    int? prevTarget;
    int? nextTarget;

    if (widget.juzNumber != null) {
      sections = repo.getVersesForJuz(widget.juzNumber!);
      appBarTitle = 'Juz ${widget.juzNumber}';
      appBarSubtitle = 'Standar Mushaf Utsmani';
      prevTarget = widget.juzNumber! > 1 ? widget.juzNumber! - 1 : null;
      nextTarget = widget.juzNumber! < 30 ? widget.juzNumber! + 1 : null;
    } else if (widget.surahNumber != null) {
      final surah = repo.getSurah(widget.surahNumber!);
      if (surah != null) {
        // Load ALL verses starting from 1 so the entire surah is displayed
        final verses = surah.verses.where((v) {
          if (widget.endVerse > 0) {
            return v.numberInSurah >= 1 && v.numberInSurah <= widget.endVerse;
          } else {
            return v.numberInSurah >= 1;
          }
        }).toList();
        sections = [MapEntry(surah, verses)];
        appBarTitle = surah.nameLatin;
        appBarSubtitle = '${surah.translation} • ${surah.revelationPlace}';
        prevTarget = widget.surahNumber! > 1 ? widget.surahNumber! - 1 : null;
        nextTarget = widget.surahNumber! < 114 ? widget.surahNumber! + 1 : null;
      }
    }

    if (sections.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Data Al-Qur\'an tidak dapat dimuat. Silakan coba kembali.')),
      );
    }

    final activeSurahNum = widget.surahNumber ?? sections.first.key.number;
    final lastReadAsync = ref.watch(lastReadPerSurahProvider(activeSurahNum));
    final lastRead = lastReadAsync.valueOrNull;

    final List<dynamic> listItems = [];
    for (final entry in sections) {
      final surah = entry.key;
      final verses = entry.value;
      listItems.add(surah);
      for (final ayat in verses) {
        listItems.add(MapEntry(surah, ayat));
      }
    }
    // Add bottom navigation footer item
    listItems.add('NAV_FOOTER');

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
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
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(appBarTitle, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 17, color: Colors.white)),
            Text(appBarSubtitle, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.goldSoft, fontWeight: FontWeight.w500)),
          ],
        ),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded, color: Colors.white, size: 22),
            tooltip: 'Pengaturan Membaca',
            onPressed: () => _showSettingsBottomSheet(context),
          ),
        ],
      ),
      body: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.all(_elderMode ? 20 : 16),
        itemCount: listItems.length,
        itemBuilder: (context, index) {
          final item = listItems[index];

          if (item == 'NAV_FOOTER') {
            return Container(
              margin: const EdgeInsets.fromLTRB(0, 16, 0, 32),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: usingDark ? 0.2 : 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: textColor,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: prevTarget != null ? AppColors.emeraldPrimary : Colors.grey.shade400),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: prevTarget != null
                          ? () {
                              if (widget.surahNumber != null) {
                                context.pushReplacement('/quran/surah?surah=$prevTarget&start=1');
                              } else if (widget.juzNumber != null) {
                                context.pushReplacement('/quran/surah?juz=$prevTarget');
                              }
                            }
                          : null,
                      icon: const Icon(Icons.arrow_back_ios_rounded, size: 14),
                      label: Text(widget.surahNumber != null ? 'Surah Seb.' : 'Juz Seb.', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: nextTarget != null ? AppColors.emeraldPrimary : Colors.grey.shade400,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      onPressed: nextTarget != null
                          ? () {
                              if (widget.surahNumber != null) {
                                context.pushReplacement('/quran/surah?surah=$nextTarget&start=1');
                              } else if (widget.juzNumber != null) {
                                context.pushReplacement('/quran/surah?juz=$nextTarget');
                              }
                            }
                          : null,
                      icon: Text(widget.surahNumber != null ? 'Surah Sel.' : 'Juz Sel.', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
                      label: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                    ),
                  ),
                ],
              ),
            );
          }

          if (item is SurahEntity) {
            final showBismillah = item.number != 9 && (item.number != 1 || widget.juzNumber == null);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (index > 0) const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.emeraldPrimary, AppColors.emeraldDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.emeraldPrimary.withValues(alpha: 0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '◈ ${item.number}',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.nameLatin,
                              style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18, color: Colors.white),
                            ),
                            Text(
                              '${item.translation} • ${item.totalVerses} Ayat • ${item.revelationPlace}',
                              style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        item.nameArabic,
                        style: GoogleFonts.amiri(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                if (showBismillah) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    alignment: Alignment.center,
                    child: Text(
                      'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                      style: GoogleFonts.amiri(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.emeraldPrimary),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
              ],
            );
          }

          final entry = item as MapEntry<SurahEntity, AyatEntity>;
          final surah = entry.key;
          final ayat = entry.value;

          final isPinned = lastRead != null && lastRead.surahNumber == surah.number && lastRead.verseNumber == ayat.numberInSurah;

          return Container(
            margin: EdgeInsets.only(bottom: _elderMode ? 24 : 16),
            padding: EdgeInsets.all(_elderMode ? 20 : 16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isPinned ? AppColors.goldLuxury : (currentThemeMode == 'sepia' ? const Color(0xFFD7CCC8) : Colors.grey.withValues(alpha: 0.15)),
                width: isPinned ? 2.0 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: usingDark ? 0.2 : 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${surah.number}:${ayat.numberInSurah}',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: AppColors.emeraldPrimary, fontSize: 13),
                      ),
                    ),
                    const Spacer(),
                    // Toggle Pin / Tandai Terakhir Dibaca Button
                    IconButton(
                      icon: Icon(
                        isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                        size: 22,
                        color: isPinned ? AppColors.goldLuxury : textColor.withValues(alpha: 0.6),
                      ),
                      tooltip: isPinned ? 'Hapus Pin (Batal Tandai)' : 'Tandai sebagai Posisi Baca Terakhir (Pin)',
                      onPressed: () async {
                        if (isPinned) {
                          await repo.clearLastRead(surah.number);
                          ref.invalidate(lastReadGlobalProvider);
                          ref.invalidate(lastReadPerSurahProvider(surah.number));
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('📍 Pin dibatalkan dari QS. ${surah.nameLatin} Ayat ${ayat.numberInSurah}'),
                              backgroundColor: Colors.grey.shade800,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        } else {
                          await repo.saveLastReadPerSurah(LastReadQuranEntity(
                            surahNumber: surah.number,
                            surahName: surah.nameLatin,
                            verseNumber: ayat.numberInSurah,
                            updatedAt: DateTime.now(),
                          ));
                          ref.invalidate(lastReadGlobalProvider);
                          ref.invalidate(lastReadPerSurahProvider(surah.number));
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('📍 Posisi baca disematkan (Pinned) di QS. ${surah.nameLatin} Ayat ${ayat.numberInSurah}!'),
                              backgroundColor: AppColors.emeraldPrimary,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                        setState(() {});
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.bookmark_add_outlined, size: 22, color: textColor),
                      tooltip: 'Bookmark Ayat',
                      onPressed: () => _showBookmarkDialog(context, surah, ayat.numberInSurah),
                    ),
                    IconButton(
                      icon: Icon(Icons.share_rounded, size: 22, color: textColor),
                      tooltip: 'Salin / Bagikan Ayat',
                      onPressed: () {
                        final shareText = '''QS. ${surah.nameLatin} Ayat ${ayat.numberInSurah}

${ayat.arabic}

"${ayat.translation}"

(Al-Qur'an Digital - Majelis Ta'lim Raudhatul Jannah)''';
                        Clipboard.setData(ClipboardData(text: shareText));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Ayat berhasil disalin ke clipboard untuk dibagikan!')),
                        );
                      },
                    ),
                  ],
                ),
                SizedBox(height: _elderMode ? 20 : 14),
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    ayat.arabic,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: GoogleFonts.amiri(
                      fontSize: settings.arabicFontSize,
                      fontWeight: FontWeight.bold,
                      height: _elderMode ? 2.6 : 2.3,
                      color: textColor,
                    ),
                  ),
                ),
                SizedBox(height: _elderMode ? 18 : 12),
                if (settings.showTranslation) ...[
                  Text(
                    '${ayat.numberInSurah}. ${ayat.translation}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: settings.translationFontSize,
                      color: currentThemeMode == 'sepia' ? const Color(0xFF5D4037) : AppColors.textSecondary,
                      height: 1.6,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          );
        },      ),
    );
  }
}
