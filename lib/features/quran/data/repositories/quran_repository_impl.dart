import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../datasources/quran_data.dart';
import '../../domain/entities/quran_entity.dart';

class QuickJumpResult {
  final int surahNumber;
  final int? startVerse;
  final int? endVerse;

  const QuickJumpResult({
    required this.surahNumber,
    this.startVerse,
    this.endVerse,
  });
}

class QuranRepository {
  static const String _keySettings = 'quran_settings_v1';
  static const String _keyBookmarks = 'quran_bookmarks_v1';
  static const String _keyFavorites = 'quran_favorites_v1';
  static const String _keyLastReadGlobal = 'quran_last_read_global_v1';
  static const String _keyLastReadPerSurahPrefix = 'quran_last_read_surah_';

  // Get all surahs
  List<SurahEntity> getSurahs() {
    try {
      return QuranData.getAllSurahs();
    } catch (_) {
      return [];
    }
  }

  SurahEntity? getSurah(int number) {
    try {
      return QuranData.getAllSurahs().firstWhere((s) => s.number == number);
    } catch (_) {
      return null;
    }
  }

  List<MapEntry<SurahEntity, List<AyatEntity>>> getVersesForJuz(int juzNumber) {
    try {
      final metadataList = QuranData.getAllJuzMetadata();
      final metadata = metadataList.firstWhere(
        (j) => j.juzNumber == juzNumber,
        orElse: () => metadataList.first,
      );

      final allSurahs = getSurahs();
      final result = <MapEntry<SurahEntity, List<AyatEntity>>>[];

      for (int sNum = metadata.startSurahNumber; sNum <= metadata.endSurahNumber; sNum++) {
        final surah = allSurahs.firstWhere((s) => s.number == sNum, orElse: () => allSurahs.first);
        final verses = surah.verses.where((v) {
          if (sNum == metadata.startSurahNumber && sNum == metadata.endSurahNumber) {
            return v.numberInSurah >= metadata.startVerseNumber && v.numberInSurah <= metadata.endVerseNumber;
          } else if (sNum == metadata.startSurahNumber) {
            return v.numberInSurah >= metadata.startVerseNumber;
          } else if (sNum == metadata.endSurahNumber) {
            return v.numberInSurah <= metadata.endVerseNumber;
          } else {
            return true;
          }
        }).toList();

        if (verses.isNotEmpty) {
          result.add(MapEntry(surah, verses));
        }
      }
      return result;
    } catch (_) {
      return [];
    }
  }

  // Quick Jump Parser supporting: 2, 2:255, 2:30-100, 18:1-10, 36
  QuickJumpResult? parseQuickJump(String input) {
    final clean = input.trim();
    if (clean.isEmpty) return null;

    if (clean.contains(':')) {
      final parts = clean.split(':');
      final surahNum = int.tryParse(parts[0].trim());
      if (surahNum == null || surahNum < 1 || surahNum > 114) return null;

      final rest = parts[1].trim();
      if (rest.contains('-')) {
        final rangeParts = rest.split('-');
        final start = int.tryParse(rangeParts[0].trim());
        final end = int.tryParse(rangeParts[1].trim());
        return QuickJumpResult(surahNumber: surahNum, startVerse: start, endVerse: end);
      } else {
        final verse = int.tryParse(rest);
        return QuickJumpResult(surahNumber: surahNum, startVerse: verse, endVerse: verse);
      }
    } else {
      final surahNum = int.tryParse(clean);
      if (surahNum == null || surahNum < 1 || surahNum > 114) return null;
      return QuickJumpResult(surahNumber: surahNum, startVerse: 1);
    }
  }

  // Settings Persistent
  Future<QuranSettingsEntity> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keySettings);
    if (jsonStr == null) return const QuranSettingsEntity();
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      return QuranSettingsEntity(
        arabicFontSize: (map['arabicFontSize'] as num?)?.toDouble() ?? 26.0,
        translationFontSize: (map['translationFontSize'] as num?)?.toDouble() ?? 14.0,
        enableColoredTajweed: map['enableColoredTajweed'] as bool? ?? true,
        showTranslation: map['showTranslation'] as bool? ?? true,
        readingMode: map['readingMode'] as String? ?? 'kajian',
      );
    } catch (_) {
      return const QuranSettingsEntity();
    }
  }

  Future<void> saveSettings(QuranSettingsEntity settings) async {
    final prefs = await SharedPreferences.getInstance();
    final map = {
      'arabicFontSize': settings.arabicFontSize,
      'translationFontSize': settings.translationFontSize,
      'enableColoredTajweed': settings.enableColoredTajweed,
      'showTranslation': settings.showTranslation,
      'readingMode': settings.readingMode,
    };
    await prefs.setString(_keySettings, jsonEncode(map));
  }

  // Bookmarks Persistent
  Future<List<BookmarkQuranEntity>> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final listStr = prefs.getStringList(_keyBookmarks) ?? [];
    return listStr.map((str) {
      try {
        return BookmarkQuranEntity.fromJson(jsonDecode(str) as Map<String, dynamic>);
      } catch (_) {
        return null;
      }
    }).whereType<BookmarkQuranEntity>().toList();
  }

  Future<void> saveBookmark(BookmarkQuranEntity bookmark) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await loadBookmarks();
    list.removeWhere((b) => b.surahNumber == bookmark.surahNumber && b.startVerse == bookmark.startVerse);
    list.insert(0, bookmark);
    final encoded = list.map((b) => jsonEncode(b.toJson())).toList();
    await prefs.setStringList(_keyBookmarks, encoded);
  }

  Future<void> removeBookmark(int surahNumber, int startVerse) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await loadBookmarks();
    list.removeWhere((b) => b.surahNumber == surahNumber && b.startVerse == startVerse);
    final encoded = list.map((b) => jsonEncode(b.toJson())).toList();
    await prefs.setStringList(_keyBookmarks, encoded);
  }

  // Surah Favorites Persistent
  Future<List<int>> loadFavoriteSurahs() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyFavorites)?.map((e) => int.parse(e)).toList() ?? [36, 18, 55, 67, 56];
  }

  Future<void> toggleFavoriteSurah(int surahNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final favs = await loadFavoriteSurahs();
    if (favs.contains(surahNumber)) {
      favs.remove(surahNumber);
    } else {
      favs.add(surahNumber);
    }
    await prefs.setStringList(_keyFavorites, favs.map((e) => e.toString()).toList());
  }

  // Last Read Global
  Future<LastReadQuranEntity?> loadLastReadGlobal() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_keyLastReadGlobal);
    if (str == null) return null;
    try {
      return LastReadQuranEntity.fromJson(jsonDecode(str) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLastReadGlobal(LastReadQuranEntity lastRead) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastReadGlobal, jsonEncode(lastRead.toJson()));
  }

  // Last Read Per Surah
  Future<LastReadQuranEntity?> loadLastReadPerSurah(int surahNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString('$_keyLastReadPerSurahPrefix$surahNumber');
    if (str == null) return null;
    try {
      return LastReadQuranEntity.fromJson(jsonDecode(str) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLastReadPerSurah(LastReadQuranEntity lastRead) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_keyLastReadPerSurahPrefix${lastRead.surahNumber}', jsonEncode(lastRead.toJson()));
    await saveLastReadGlobal(lastRead);
  }

  Future<void> clearLastRead(int surahNumber) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_keyLastReadPerSurahPrefix$surahNumber');
    final globalStr = prefs.getString(_keyLastReadGlobal);
    if (globalStr != null) {
      try {
        final global = LastReadQuranEntity.fromJson(jsonDecode(globalStr) as Map<String, dynamic>);
        if (global.surahNumber == surahNumber) {
          await prefs.remove(_keyLastReadGlobal);
        }
      } catch (_) {}
    }
  }
}
