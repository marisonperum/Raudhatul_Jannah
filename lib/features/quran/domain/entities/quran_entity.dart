class SurahEntity {
  final int number;
  final String nameArabic;
  final String nameLatin;
  final String translation;
  final int totalVerses;
  final String revelationPlace; // Makkiyah / Madaniyah
  final int juzStart;
  final List<AyatEntity> verses;

  const SurahEntity({
    required this.number,
    required this.nameArabic,
    required this.nameLatin,
    required this.translation,
    required this.totalVerses,
    required this.revelationPlace,
    required this.juzStart,
    required this.verses,
  });

  factory SurahEntity.fromJson(Map<String, dynamic> json) {
    return SurahEntity(
      number: json['number'] as int,
      nameArabic: json['nameArabic'] as String,
      nameLatin: json['nameLatin'] as String,
      translation: json['translation'] as String,
      totalVerses: json['totalVerses'] as int,
      revelationPlace: json['revelationPlace'] as String,
      juzStart: json['juzStart'] as int,
      verses: (json['verses'] as List<dynamic>?)
              ?.map((v) => AyatEntity.fromJson(v as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'nameArabic': nameArabic,
      'nameLatin': nameLatin,
      'translation': translation,
      'totalVerses': totalVerses,
      'revelationPlace': revelationPlace,
      'juzStart': juzStart,
      'verses': verses.map((v) => v.toJson()).toList(),
    };
  }
}

class AyatEntity {
  final int numberInSurah;
  final int juz;
  final int page;
  final String arabic;
  final String translation;

  const AyatEntity({
    required this.numberInSurah,
    required this.juz,
    required this.page,
    required this.arabic,
    required this.translation,
  });

  factory AyatEntity.fromJson(Map<String, dynamic> json) {
    return AyatEntity(
      numberInSurah: json['numberInSurah'] as int,
      juz: json['juz'] as int,
      page: json['page'] as int,
      arabic: json['arabic'] as String,
      translation: json['translation'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'numberInSurah': numberInSurah,
      'juz': juz,
      'page': page,
      'arabic': arabic,
      'translation': translation,
    };
  }
}

class JuzMetadataEntity {
  final int juzNumber;
  final int startSurahNumber;
  final String startSurahName;
  final int startVerseNumber;
  final int endSurahNumber;
  final String endSurahName;
  final int endVerseNumber;

  const JuzMetadataEntity({
    required this.juzNumber,
    required this.startSurahNumber,
    required this.startSurahName,
    required this.startVerseNumber,
    required this.endSurahNumber,
    required this.endSurahName,
    required this.endVerseNumber,
  });
}

class BookmarkQuranEntity {
  final int surahNumber;
  final String surahName;
  final int startVerse;
  final int? endVerse; // null jika hanya 1 ayat, diisi jika rentang ayat (e.g. 30-100)
  final String note;
  final DateTime createdAt;

  const BookmarkQuranEntity({
    required this.surahNumber,
    required this.surahName,
    required this.startVerse,
    this.endVerse,
    required this.note,
    required this.createdAt,
  });

  String get displayRange => endVerse != null && endVerse != startVerse
      ? '$startVerse - $endVerse'
      : '$startVerse';

  factory BookmarkQuranEntity.fromJson(Map<String, dynamic> json) {
    return BookmarkQuranEntity(
      surahNumber: json['surahNumber'] as int,
      surahName: json['surahName'] as String,
      startVerse: json['startVerse'] as int,
      endVerse: json['endVerse'] as int?,
      note: json['note'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'surahNumber': surahNumber,
      'surahName': surahName,
      'startVerse': startVerse,
      'endVerse': endVerse,
      'note': note,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class LastReadQuranEntity {
  final int surahNumber;
  final String surahName;
  final int verseNumber;
  final DateTime updatedAt;

  const LastReadQuranEntity({
    required this.surahNumber,
    required this.surahName,
    required this.verseNumber,
    required this.updatedAt,
  });

  factory LastReadQuranEntity.fromJson(Map<String, dynamic> json) {
    return LastReadQuranEntity(
      surahNumber: json['surahNumber'] as int,
      surahName: json['surahName'] as String,
      verseNumber: json['verseNumber'] as int,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'surahNumber': surahNumber,
      'surahName': surahName,
      'verseNumber': verseNumber,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class QuranSettingsEntity {
  final double arabicFontSize;
  final double translationFontSize;
  final bool enableColoredTajweed; // Struktur dipertahankan untuk versi berikutnya (default: false)
  final bool showTranslation;
  final String readingMode; // 'mushaf' atau 'kajian'

  const QuranSettingsEntity({
    this.arabicFontSize = 26.0,
    this.translationFontSize = 14.0,
    this.enableColoredTajweed = false, // Nonaktifkan secara default untuk versi 1.0
    this.showTranslation = true,
    this.readingMode = 'kajian',
  });

  QuranSettingsEntity copyWith({
    double? arabicFontSize,
    double? translationFontSize,
    bool? enableColoredTajweed,
    bool? showTranslation,
    String? readingMode,
  }) {
    return QuranSettingsEntity(
      arabicFontSize: arabicFontSize ?? this.arabicFontSize,
      translationFontSize: translationFontSize ?? this.translationFontSize,
      enableColoredTajweed: enableColoredTajweed ?? this.enableColoredTajweed,
      showTranslation: showTranslation ?? this.showTranslation,
      readingMode: readingMode ?? this.readingMode,
    );
  }
}
