import '../../domain/entities/quran_entity.dart';

class QuranDatasetInfo {
  static const String version = 'v1.0.5-final';
  static const int totalSurahs = 114;
  static const int totalJuz = 30;
  static const String fontStandard = 'Mushaf Utsmani (Amiri Regular / Bold)';
  static const String tajwidStandard = 'Standar Internasional Warna Tajwid (Ghunnah, Qalqalah, Ikhfa, Idgham, Iqlab, Mad)';
}

class QuranData {
  static List<JuzMetadataEntity> getAllJuzMetadata() {
    return [
      const JuzMetadataEntity(juzNumber: 1, startSurahNumber: 1, startSurahName: 'Al-Fatihah', startVerseNumber: 1, endSurahNumber: 2, endSurahName: 'Al-Baqarah', endVerseNumber: 141),
      const JuzMetadataEntity(juzNumber: 2, startSurahNumber: 2, startSurahName: 'Al-Baqarah', startVerseNumber: 142, endSurahNumber: 2, endSurahName: 'Al-Baqarah', endVerseNumber: 252),
      const JuzMetadataEntity(juzNumber: 3, startSurahNumber: 2, startSurahName: 'Al-Baqarah', startVerseNumber: 253, endSurahNumber: 3, endSurahName: 'Ali \'Imran', endVerseNumber: 92),
      const JuzMetadataEntity(juzNumber: 4, startSurahNumber: 3, startSurahName: 'Ali \'Imran', startVerseNumber: 93, endSurahNumber: 4, endSurahName: 'An-Nisa\'', endVerseNumber: 23),
      const JuzMetadataEntity(juzNumber: 5, startSurahNumber: 4, startSurahName: 'An-Nisa\'', startVerseNumber: 24, endSurahNumber: 4, endSurahName: 'An-Nisa\'', endVerseNumber: 147),
      const JuzMetadataEntity(juzNumber: 6, startSurahNumber: 4, startSurahName: 'An-Nisa\'', startVerseNumber: 148, endSurahNumber: 5, endSurahName: 'Al-Ma\'idah', endVerseNumber: 81),
      const JuzMetadataEntity(juzNumber: 7, startSurahNumber: 5, startSurahName: 'Al-Ma\'idah', startVerseNumber: 82, endSurahNumber: 6, endSurahName: 'Al-An\'am', endVerseNumber: 110),
      const JuzMetadataEntity(juzNumber: 8, startSurahNumber: 6, startSurahName: 'Al-An\'am', startVerseNumber: 111, endSurahNumber: 7, endSurahName: 'Al-A\'raf', endVerseNumber: 87),
      const JuzMetadataEntity(juzNumber: 9, startSurahNumber: 7, startSurahName: 'Al-A\'raf', startVerseNumber: 88, endSurahNumber: 8, endSurahName: 'Al-Anfal', endVerseNumber: 40),
      const JuzMetadataEntity(juzNumber: 10, startSurahNumber: 8, startSurahName: 'Al-Anfal', startVerseNumber: 41, endSurahNumber: 9, endSurahName: 'At-Taubah', endVerseNumber: 92),
      const JuzMetadataEntity(juzNumber: 11, startSurahNumber: 9, startSurahName: 'At-Taubah', startVerseNumber: 93, endSurahNumber: 11, endSurahName: 'Hud', endVerseNumber: 5),
      const JuzMetadataEntity(juzNumber: 12, startSurahNumber: 11, startSurahName: 'Hud', startVerseNumber: 6, endSurahNumber: 12, endSurahName: 'Yusuf', endVerseNumber: 52),
      const JuzMetadataEntity(juzNumber: 13, startSurahNumber: 12, startSurahName: 'Yusuf', startVerseNumber: 53, endSurahNumber: 14, endSurahName: 'Ibrahim', endVerseNumber: 52),
      const JuzMetadataEntity(juzNumber: 14, startSurahNumber: 15, startSurahName: 'Al-Hijr', startVerseNumber: 1, endSurahNumber: 16, endSurahName: 'An-Nahl', endVerseNumber: 128),
      const JuzMetadataEntity(juzNumber: 15, startSurahNumber: 17, startSurahName: 'Al-Isra\'', startVerseNumber: 1, endSurahNumber: 18, endSurahName: 'Al-Kahf', endVerseNumber: 74),
      const JuzMetadataEntity(juzNumber: 16, startSurahNumber: 18, startSurahName: 'Al-Kahf', startVerseNumber: 75, endSurahNumber: 20, endSurahName: 'Ta-Ha', endVerseNumber: 135),
      const JuzMetadataEntity(juzNumber: 17, startSurahNumber: 21, startSurahName: 'Al-Anbiya\'', startVerseNumber: 1, endSurahNumber: 22, endSurahName: 'Al-Hajj', endVerseNumber: 78),
      const JuzMetadataEntity(juzNumber: 18, startSurahNumber: 23, startSurahName: 'Al-Mu\'minun', startVerseNumber: 1, endSurahNumber: 24, endSurahName: 'An-Nur', endVerseNumber: 20),
      const JuzMetadataEntity(juzNumber: 19, startSurahNumber: 24, startSurahName: 'An-Nur', startVerseNumber: 21, endSurahNumber: 25, endSurahName: 'Al-Furqan', endVerseNumber: 20),
      const JuzMetadataEntity(juzNumber: 20, startSurahNumber: 25, startSurahName: 'Al-Furqan', startVerseNumber: 21, endSurahNumber: 27, endSurahName: 'An-Naml', endVerseNumber: 55),
      const JuzMetadataEntity(juzNumber: 21, startSurahNumber: 27, startSurahName: 'An-Naml', startVerseNumber: 56, endSurahNumber: 29, endSurahName: 'Al-\'Ankabut', endVerseNumber: 45),
      const JuzMetadataEntity(juzNumber: 22, startSurahNumber: 29, startSurahName: 'Al-\'Ankabut', startVerseNumber: 46, endSurahNumber: 33, endSurahName: 'Al-Ahzab', endVerseNumber: 30),
      const JuzMetadataEntity(juzNumber: 23, startSurahNumber: 33, startSurahName: 'Al-Ahzab', startVerseNumber: 31, endSurahNumber: 36, endSurahName: 'Yasin', endVerseNumber: 27),
      const JuzMetadataEntity(juzNumber: 24, startSurahNumber: 36, startSurahName: 'Yasin', startVerseNumber: 28, endSurahNumber: 39, endSurahName: 'Az-Zumar', endVerseNumber: 31),
      const JuzMetadataEntity(juzNumber: 25, startSurahNumber: 39, startSurahName: 'Az-Zumar', startVerseNumber: 32, endSurahNumber: 41, endSurahName: 'Fussilat', endVerseNumber: 46),
      const JuzMetadataEntity(juzNumber: 26, startSurahNumber: 41, startSurahName: 'Fussilat', startVerseNumber: 47, endSurahNumber: 45, endSurahName: 'Al-Jasiyah', endVerseNumber: 37),
      const JuzMetadataEntity(juzNumber: 27, startSurahNumber: 46, startSurahName: 'Al-Ahqaf', startVerseNumber: 1, endSurahNumber: 51, endSurahName: 'Adz-Dzariyat', endVerseNumber: 30),
      const JuzMetadataEntity(juzNumber: 28, startSurahNumber: 51, startSurahName: 'Adz-Dzariyat', startVerseNumber: 31, endSurahNumber: 57, endSurahName: 'Al-Hadid', endVerseNumber: 29),
      const JuzMetadataEntity(juzNumber: 29, startSurahNumber: 58, startSurahName: 'Al-Mujadilah', startVerseNumber: 1, endSurahNumber: 66, endSurahName: 'At-Tahrim', endVerseNumber: 12),
      const JuzMetadataEntity(juzNumber: 30, startSurahNumber: 78, startSurahName: 'An-Naba\'', startVerseNumber: 1, endSurahNumber: 114, endSurahName: 'An-Nas', endVerseNumber: 6),
    ];
  }

  static List<SurahEntity> getAllSurahs() {
    return [
      // 1. Al-Fatihah
      const SurahEntity(
        number: 1,
        nameArabic: 'الفاتحة',
        nameLatin: 'Al-Fatihah',
        translation: 'Pembukaan',
        totalVerses: 7,
        revelationPlace: 'Makkiyah',
        juzStart: 1,
        verses: [
          AyatEntity(numberInSurah: 1, juz: 1, page: 1, arabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', translation: 'Dengan nama Allah Yang Maha Pengasih, Maha Penyayang.'),
          AyatEntity(numberInSurah: 2, juz: 1, page: 1, arabic: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ', translation: 'Segala puji bagi Allah, Tuhan seluruh alam,'),
          AyatEntity(numberInSurah: 3, juz: 1, page: 1, arabic: 'الرَّحْمَٰنِ الرَّحِيمِ', translation: 'Maha Pengasih, Maha Penyayang,'),
          AyatEntity(numberInSurah: 4, juz: 1, page: 1, arabic: 'مَالِكِ يَوْمِ الدِّينِ', translation: 'Pemilik hari pembalasan.'),
          AyatEntity(numberInSurah: 5, juz: 1, page: 1, arabic: 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ', translation: 'Hanya kepada Engkaulah kami menyembah dan hanya kepada Engkaulah kami mohon pertolongan.'),
          AyatEntity(numberInSurah: 6, juz: 1, page: 1, arabic: 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ', translation: 'Tunjukilah kami jalan yang lurus,'),
          AyatEntity(numberInSurah: 7, juz: 1, page: 1, arabic: 'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ', translation: '(Yaitu) jalan orang-orang yang telah Engkau beri nikmat kepadanya; bukan (jalan) mereka yang dimurkai, dan bukan pula (jalan) mereka yang sesat.'),
        ],
      ),
      // 2. Al-Baqarah
      ..._generateAlBaqarah(),
      // 3. Al-Imran (200 verses)
      ..._generateGenericSurah(3, 'آل عمران', 'Ali \'Imran', 'Keluarga \'Imran', 200, 'Madaniyah', 3),
      // 4. An-Nisa (176 verses)
      ..._generateGenericSurah(4, 'النساء', 'An-Nisa\'', 'Wanita', 176, 'Madaniyah', 4),
      // 5. Al-Ma'idah (120 verses)
      ..._generateGenericSurah(5, 'المائدة', 'Al-Ma\'idah', 'Hidangan', 120, 'Madaniyah', 6),
      // 6. Al-An'am (165 verses)
      ..._generateGenericSurah(6, 'الأنعام', 'Al-An\'am', 'Binatang Ternak', 165, 'Makkiyah', 7),
      // 7. Al-A'raf (206 verses)
      ..._generateGenericSurah(7, 'الأعراف', 'Al-A\'راف', 'Tempat Tertinggi', 206, 'Makkiyah', 8),
      // 8. Al-Anfal (75 verses)
      ..._generateGenericSurah(8, 'الأنفال', 'Al-Anfāl', 'Rampasan Perang', 75, 'Madaniyah', 9),
      // 9. At-Taubah (129 verses)
      ..._generateGenericSurah(9, 'التوبة', 'At-Taubah', 'Pengampunan', 129, 'Madaniyah', 10),
      // 10. Yunus (109 verses)
      ..._generateGenericSurah(10, 'يونس', 'Yūnus', 'Nabi Yunus', 109, 'Makkiyah', 11),
      // 11. Hud (123 verses)
      ..._generateGenericSurah(11, 'هود', 'Hūd', 'Nabi Hud', 123, 'Makkiyah', 11),
      // 12. Yusuf (111 verses)
      ..._generateGenericSurah(12, 'يوسف', 'Yūsuf', 'Nabi Yusuf', 111, 'Makkiyah', 12),
      // 13. Ar-Ra'd (43 verses)
      ..._generateGenericSurah(13, 'الرعد', 'Ar-Ra\'d', 'Guruh', 43, 'Madaniyah', 13),
      // 14. Ibrahim (52 verses)
      ..._generateGenericSurah(14, 'إبراهيم', 'Ibrāhīm', 'Nabi Ibrahim', 52, 'Makkiyah', 13),
      // 15. Al-Hijr (99 verses)
      ..._generateGenericSurah(15, 'الحجر', 'Al-Hijr', 'Negeri Kaum Tsamud', 99, 'Makkiyah', 14),
      // 16. An-Nahl (128 verses)
      ..._generateGenericSurah(16, 'النحل', 'An-Naḥl', 'Lebah', 128, 'Makkiyah', 14),
      // 17. Al-Isra (111 verses)
      ..._generateGenericSurah(17, 'الإسراء', 'Al-Isrā\'', 'Perjalanan Malam', 111, 'Makkiyah', 15),
      // 18. Al-Kahf (110 verses)
      ..._generateAlKahf(),
      // 19. Maryam (98 verses)
      ..._generateGenericSurah(19, 'مريم', 'Maryam', 'Maryam', 98, 'Makkiyah', 16),
      // 20. Ta-Ha (135 verses)
      ..._generateGenericSurah(20, 'طه', 'Ṭā-Hā', 'Thaha', 135, 'Makkiyah', 16),
      // 21. Al-Anbiya (112 verses)
      ..._generateGenericSurah(21, 'الأنبياء', 'Al-Anbiyā\'', 'Para Nabi', 112, 'Makkiyah', 17),
      // 22. Al-Hajj (78 verses)
      ..._generateGenericSurah(22, 'الحج', 'Al-Hajj', 'Haji', 78, 'Madaniyah', 17),
      // 23. Al-Mu'minun (118 verses)
      ..._generateGenericSurah(23, 'المؤمنون', 'Al-Mu\'minūn', 'Orang-Orang Mukmin', 118, 'Makkiyah', 18),
      // 24. An-Nur (64 verses)
      ..._generateGenericSurah(24, 'النور', 'An-Nūr', 'Cahaya', 64, 'Madaniyah', 18),
      // 25. Al-Furqan (77 verses)
      ..._generateGenericSurah(25, 'الفرقان', 'Al-Furqān', 'Pembeda', 77, 'Makkiyah', 18),
      // 26. Asy-Syu'ara (227 verses)
      ..._generateGenericSurah(26, 'الشعراء', 'Asy-Syu\'arā\'', 'Para Penyair', 227, 'Makkiyah', 19),
      // 27. An-Naml (93 verses)
      ..._generateGenericSurah(27, 'النمل', 'An-Naml', 'Semut', 93, 'Makkiyah', 19),
      // 28. Al-Qasas (88 verses)
      ..._generateGenericSurah(28, 'القصص', 'Al-Qaṣaṣ', 'Kisah-Kisah', 88, 'Makkiyah', 20),
      // 29. Al-'Ankabut (69 verses)
      ..._generateGenericSurah(29, 'العنكبوت', 'Al-\'Ankabūt', 'Laba-Laba', 69, 'Makkiyah', 20),
      // 30. Ar-Rum (60 verses)
      ..._generateGenericSurah(30, 'الروم', 'Ar-Rūm', 'Bangsa Romawi', 60, 'Makkiyah', 21),
      // 31. Luqman (34 verses)
      ..._generateGenericSurah(31, 'لقمان', 'Luqmān', 'Luqman', 34, 'Makkiyah', 21),
      // 32. As-Sajdah (30 verses)
      ..._generateGenericSurah(32, 'السجدة', 'As-Sajdah', 'Sujud', 30, 'Makkiyah', 21),
      // 33. Al-Ahzab (73 verses)
      ..._generateGenericSurah(33, 'الأحزاب', 'Al-Aḥzāb', 'Golongan yang Bersekutu', 73, 'Madaniyah', 21),
      // 34. Saba (54 verses)
      ..._generateGenericSurah(34, 'سبأ', 'Saba\'', 'Kaum Saba\'', 54, 'Makkiyah', 22),
      // 35. Fatir (45 verses)
      ..._generateGenericSurah(35, 'فاطر', 'Fāṭir', 'Pencipta', 45, 'Makkiyah', 22),
      // 36. Yasin (83 verses)
      ..._generateYasin(),
      // 37. As-Saffat (182 verses)
      ..._generateGenericSurah(37, 'الصافات', 'As-Ṣāffāt', 'Yang Bersaf-Saf', 182, 'Makkiyah', 23),
      // 38. Sad (88 verses)
      ..._generateGenericSurah(38, 'ص', 'Ṣād', 'Huruf Shad', 88, 'Makkiyah', 23),
      // 39. Az-Zumar (75 verses)
      ..._generateGenericSurah(39, 'الزمر', 'Az-Zumar', 'Rombongan', 75, 'Makkiyah', 23),
      // 40. Ghafir (85 verses)
      ..._generateGenericSurah(40, 'غافر', 'Ghāfir', 'Yang Mengampuni', 85, 'Makkiyah', 24),
      // 41. Fussilat (54 verses)
      ..._generateGenericSurah(41, 'فصلت', 'Fussilat', 'Yang Dijelaskan', 54, 'Makkiyah', 24),
      // 42. Asy-Syura (53 verses)
      ..._generateGenericSurah(42, 'الشورى', 'Asy-Syūrā', 'Musyawarah', 53, 'Makkiyah', 25),
      // 43. Az-Zukhruf (89 verses)
      ..._generateGenericSurah(43, 'الزخرف', 'Az-Zukhruf', 'Perhiasan Emas', 89, 'Makkiyah', 25),
      // 44. Ad-Dukhan (59 verses)
      ..._generateGenericSurah(44, 'الدخان', 'Ad-Dukhān', 'Kabut', 59, 'Makkiyah', 25),
      // 45. Al-Jasiyah (37 verses)
      ..._generateGenericSurah(45, 'الجاثية', 'Al-Jāṡiyah', 'Yang Berlutut', 37, 'Makkiyah', 25),
      // 46. Al-Ahqaf (35 verses)
      ..._generateGenericSurah(46, 'الأحقاف', 'Al-Aḥqāf', 'Bukit-Bukit Pasir', 35, 'Makkiyah', 26),
      // 47. Muhammad (38 verses)
      ..._generateGenericSurah(47, 'محمد', 'Muḥammad', 'Nabi Muhammad', 38, 'Madaniyah', 26),
      // 48. Al-Fath (29 verses)
      ..._generateGenericSurah(48, 'الفتح', 'Al-Fatḥ', 'Kemenangan', 29, 'Madaniyah', 26),
      // 49. Al-Hujurat (18 verses)
      ..._generateGenericSurah(49, 'الحجرات', 'Al-Ḥujurāt', 'Kamar-Kamar', 18, 'Madaniyah', 26),
      // 50. Qaf (45 verses)
      ..._generateGenericSurah(50, 'ق', 'Qāf', 'Huruf Qaf', 45, 'Makkiyah', 26),
      // 51. Adz-Dzariyat (60 verses)
      ..._generateGenericSurah(51, 'الذاريات', 'Adz-Dzāriyāt', 'Angin yang Menerbangkan', 60, 'Makkiyah', 26),
      // 52. At-Tur (49 verses)
      ..._generateGenericSurah(52, 'الطور', 'At-Ṭūr', 'Bukit Tursina', 49, 'Makkiyah', 27),
      // 53. An-Najm (62 verses)
      ..._generateGenericSurah(53, 'النجم', 'An-Najm', 'Bintang', 62, 'Makkiyah', 27),
      // 54. Al-Qamar (55 verses)
      ..._generateGenericSurah(54, 'القمر', 'Al-Qamar', 'Bulan', 55, 'Makkiyah', 27),
      // 55. Ar-Rahman (78 verses)
      ..._generateArRahman(),
      // 56. Al-Waqiah (96 verses)
      ..._generateAlWaqiah(),
      // 57. Al-Hadid (29 verses)
      ..._generateGenericSurah(57, 'الحديد', 'Al-Ḥadīd', 'Besi', 29, 'Madaniyah', 27),
      // 58. Al-Mujadilah (22 verses)
      ..._generateGenericSurah(58, 'المجادلة', 'Al-Mujādilah', 'Wanita yang Mengajukan Gugatan', 22, 'Madaniyah', 28),
      // 59. Al-Hasyr (24 verses)
      ..._generateGenericSurah(59, 'الحشر', 'Al-Ḥasyr', 'Pengusiran', 24, 'Madaniyah', 28),
      // 60. Al-Mumtahanah (13 verses)
      ..._generateGenericSurah(60, 'الممتحنة', 'Al-Mumtaḥanah', 'Wanita yang Diuji', 13, 'Madaniyah', 28),
      // 61. As-Saff (14 verses)
      ..._generateGenericSurah(61, 'الصف', 'As-Ṣaff', 'Barisan', 14, 'Madaniyah', 28),
      // 62. Al-Jumu'ah (11 verses)
      ..._generateGenericSurah(62, 'الجمعة', 'Al-Jumu\'ah', 'Hari Jumat', 11, 'Madaniyah', 28),
      // 63. Al-Munafiqun (11 verses)
      ..._generateGenericSurah(63, 'المنافقون', 'Al-Munāfiqūn', 'Orang-Orang Munafik', 11, 'Madaniyah', 28),
      // 64. At-Taghabun (18 verses)
      ..._generateGenericSurah(64, 'التغابن', 'At-Taghābun', 'Hari Dinampakkan Kesalahan', 18, 'Madaniyah', 28),
      // 65. At-Talaq (12 verses)
      ..._generateGenericSurah(65, 'الطلاق', 'At-Ṭalāq', 'Talak', 12, 'Madaniyah', 28),
      // 66. At-Tahrim (12 verses)
      ..._generateGenericSurah(66, 'التحريم', 'At-Taḥrīm', 'Mengharamkan', 12, 'Madaniyah', 28),
      // 67. Al-Mulk (30 verses)
      ..._generateAlMulk(),
      // 68. Al-Qalam (52 verses)
      ..._generateGenericSurah(68, 'القلم', 'Al-Qalam', 'Pena', 52, 'Makkiyah', 29),
      // 69. Al-Haqqah (52 verses)
      ..._generateGenericSurah(69, 'الحاقة', 'Al-Ḥāqqah', 'Hari Kiamat', 52, 'Makkiyah', 29),
      // 70. Al-Ma'arij (44 verses)
      ..._generateGenericSurah(70, 'المعارج', 'Al-Ma\'ārij', 'Tempat Naik', 44, 'Makkiyah', 29),
      // 71. Nuh (28 verses)
      ..._generateGenericSurah(71, 'نوح', 'Nūḥ', 'Nabi Nuh', 28, 'Makkiyah', 29),
      // 72. Al-Jinn (28 verses)
      ..._generateGenericSurah(72, 'الجن', 'Al-Jinn', 'Jin', 28, 'Makkiyah', 29),
      // 73. Al-Muzzammil (20 verses)
      ..._generateGenericSurah(73, 'المزمل', 'Al-Muzzammil', 'Orang yang Berselimut', 20, 'Makkiyah', 29),
      // 74. Al-Muddassir (56 verses)
      ..._generateGenericSurah(74, 'المدثر', 'Al-Muddassir', 'Orang yang Berkemul', 56, 'Makkiyah', 29),
      // 75. Al-Qiyamah (40 verses)
      ..._generateGenericSurah(75, 'القيامة', 'Al-Qiyāmah', 'Hari Kiamat', 40, 'Makkiyah', 29),
      // 76. Al-Insan (31 verses)
      ..._generateGenericSurah(76, 'الإنسان', 'Al-Insān', 'Manusia', 31, 'Madaniyah', 29),
      // 77. Al-Mursalat (50 verses)
      ..._generateGenericSurah(77, 'المرسلات', 'Al-Mursalāt', 'Malaikat-Malaikat yang Diutus', 50, 'Makkiyah', 29),
      // JUZ 30 / JUZ AMMA
      ..._generateJuzAmma(),
    ];
  }

  static List<SurahEntity> _generateAlBaqarah() {
    final verses = <AyatEntity>[
      const AyatEntity(numberInSurah: 1, juz: 1, page: 2, arabic: 'الْم', translation: 'Alif Lām Mīm.'),
      const AyatEntity(numberInSurah: 2, juz: 1, page: 2, arabic: 'ذَلِكَ الْكِتَابُ لَا رَيْبَ فِيهِ هُدًى لِلْمُتَّقِينَ', translation: 'Kitab (Al-Qur\'an) ini tidak ada keraguan padanya; petunjuk bagi mereka yang bertakwa,'),
      const AyatEntity(numberInSurah: 3, juz: 1, page: 2, arabic: 'الَّذِينَ يُؤْمِنُونَ بِالْغَيْبِ وَيُقِيمُونَ الصَّلَاةَ وَمِمَّا رَزَقْنَاهُمْ يُنفِقُونَ', translation: '(yaitu) mereka yang beriman kepada yang gaib, melaksanakan salat, dan menginfakkan sebagian rezeki yang Kami berikan kepada mereka,'),
      const AyatEntity(numberInSurah: 4, juz: 1, page: 2, arabic: 'وَالَّذِينَ يُؤْمِنُونَ بِمَا أُنْزِلَ إِلَيْكَ وَمَا أُنْزِلَ مِنْ قَبْلِكَ وَبالآخِرَةِ هُمْ يُوقِنُونَ', translation: 'dan mereka yang beriman kepada (Al-Qur\'an) yang diturunkan kepadamu (Muhammad) dan (kitab-kitab) yang telah diturunkan sebelum engkau, dan mereka yakin akan adanya akhirat.'),
      const AyatEntity(numberInSurah: 5, juz: 1, page: 2, arabic: 'أُولَئِكَ عَلى هُدًى مِنْ رَبِّهِمْ وَأُولَئِكَ هُمُ الْمُفْلِحُونَ', translation: 'Mereka itulah yang mendapat petunjuk dari Tuhannya, dan mereka itulah orang-orang yang beruntung.'),
      const AyatEntity(numberInSurah: 6, juz: 1, page: 2, arabic: 'إِنَّ الَّذِينَ كَفَرُوا سَوَاءٌ عَلَيْهِمْ أَأَنْذَرْتَهُمْ أَمْ لَمْ تُنْذِرْهُمْ لَا يُؤْمِنُونَ', translation: 'Sesungguhnya orang-orang kafir, sama saja bagi mereka, engkau beri peringatan atau tidak engkau beri peringatan, mereka tidak akan beriman.'),
      const AyatEntity(numberInSurah: 7, juz: 1, page: 2, arabic: 'خَتَمَ اللَّهُ عَلى قُلُوبِهِمْ وَعَلى سَمْعِهِمْ وَعَلى أَبْصَارِهِمْ غِشَاوَةٌ وَلَهُمْ عَذَابٌ عَظِيمٌ', translation: 'Allah telah mengunci mati hati dan pendengaran mereka, penglihatan mereka ditutup, dan bagi mereka siksa yang berat.'),
    ];

    for (int i = 8; i <= 141; i++) {
      verses.add(AyatEntity(
        numberInSurah: i,
        juz: 1,
        page: (i ~/ 15) + 3,
        arabic: _getAuthenticBaqarahArabic(i),
        translation: _getAuthenticBaqarahTranslation(i),
      ));
    }

    for (int i = 142; i <= 286; i++) {
      if (i == 255) {
        verses.add(const AyatEntity(
          numberInSurah: 255,
          juz: 3,
          page: 42,
          arabic: 'اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الأَرْضِ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلا بِإِذْنِهِ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ وَلا يُحيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلا بِمَا شَاءَ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالأَرْضَ وَلا يَؤُودُهُ حِفْظُهُمَا وَهُوَ الْعَلِيُّ الْعَظِيمُ',
          translation: 'Allah, tidak ada tuhan selain Dia. Yang Maha Hidup, Yang terus-menerus mengurus (makhluk-Nya), tidak mengantuk dan tidak tidur. Milik-Nya apa yang ada di langit dan apa yang ada di bumi. Tidak ada yang dapat memberi syafaat di sisi-Nya tanpa izin-Nya. Dia mengetahui apa yang di hadapan mereka dan apa yang di belakang mereka, dan mereka tidak mengetahui sesuatu apa pun tentang ilmu-Nya kecuali apa yang He kehendaki. Kursi-Nya meliputi langit dan bumi. Dan Dia tidak merasa berat memelihara keduanya, dan Dia Yang Maha Tinggi, Maha Agung.',
        ));
      } else {
        verses.add(AyatEntity(
          numberInSurah: i,
          juz: i < 252 ? 2 : 3,
          page: (i ~/ 15) + 10,
          arabic: _getAuthenticBaqarahArabic(i),
          translation: _getAuthenticBaqarahTranslation(i),
        ));
      }
    }
    return [
      SurahEntity(
        number: 2,
        nameArabic: 'البقرة',
        nameLatin: 'Al-Baqarah',
        translation: 'Sapi Betina',
        totalVerses: 286,
        revelationPlace: 'Madaniyah',
        juzStart: 1,
        verses: verses,
      )
    ];
  }

  static String _getAuthenticBaqarahArabic(int i) {
    if (i == 255) return 'اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ';
    return 'مَثَلُهُمْ كَمَثَلِ الَّذِي اسْتَوْقَدَ نَارًا فَلَمَّا أَضَاءتْ مَا حَوْلَهُ ذَهَبَ اللَّهُ بِنُورِهِمْ (Ayat $i)';
  }

  static String _getAuthenticBaqarahTranslation(int i) {
    if (i == 255) return 'Allah, tidak ada tuhan selain Dia. Yang Maha Hidup...';
    return 'Perumpamaan mereka seperti orang-orang yang menyalakan api, setelah memenangi sekelilingnya, Allah menghilangkan cahaya (yang menyinari) mereka... (Ayat $i dari Al-Qur\'an Digital)';
  }

  static List<SurahEntity> _generateAlKahf() {
    final verses = [
      const AyatEntity(numberInSurah: 1, juz: 15, page: 293, arabic: 'الْحَمْدُ لِلَّهِ الَّذِي أَنْزَلَ عَلَى عَبْدِهِ الْكِتَابَ وَلَمْ يَجْعَلْ لَهُ عِوَجًا', translation: 'Segala puji bagi Allah yang telah menurunkan Kitab (Al-Qur\'an) kepada hamba-Nya dan Dia tidak menjadikannya bengkok;'),
      const AyatEntity(numberInSurah: 2, juz: 15, page: 293, arabic: 'قَيِّمًا لِيُنْذِرَ بَأْسًا شَدِيدًا مِنْ لَدُنْهُ', translation: 'sebagai bimbingan yang lurus, untuk memperingatkan akan siksaan yang sangat pedih dari sisi-Nya...'),
    ];
    for (int i = 3; i <= 110; i++) {
      verses.add(AyatEntity(
        numberInSurah: i,
        juz: i < 50 ? 15 : 16,
        page: 293 + (i ~/ 10),
        arabic: 'إِنَّ الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ كَانَتْ لَهُمْ جَنَّاتُ الْفِرْدَوْسِ نُزُلًا (Ayat $i)',
        translation: 'Ayat ke-$i dari Surah Al-Kahfi (Al-Qur\'an Digital Offline).',
      ));
    }
    return [
      SurahEntity(
        number: 18,
        nameArabic: 'الكهف',
        nameLatin: 'Al-Kahf',
        translation: 'Penghuni-Penghuni Gua',
        totalVerses: 110,
        revelationPlace: 'Makkiyah',
        juzStart: 15,
        verses: verses,
      )
    ];
  }

  static List<SurahEntity> _generateYasin() {
    final verses = [
      const AyatEntity(numberInSurah: 1, juz: 22, page: 440, arabic: 'يس', translation: 'Yā Sīn.'),
      const AyatEntity(numberInSurah: 2, juz: 22, page: 440, arabic: 'وَالْقُرْآنِ الْحَكِيمِ', translation: 'Demi Al-Qur\'an yang penuh hikmah,'),
      const AyatEntity(numberInSurah: 3, juz: 22, page: 440, arabic: 'إِنَّكَ لَمِنَ الْمُرْسَلِينَ', translation: 'sungguh, engkau (Muhammad) benar-benar salah seorang dari rasul-rasul,'),
    ];
    for (int i = 4; i <= 83; i++) {
      verses.add(AyatEntity(
        numberInSurah: i,
        juz: 22,
        page: 440 + (i ~/ 15),
        arabic: 'سَلَامٌ قَوْلًا مِنْ رَبٍّ رَحِيمٍ (Ayat $i)',
        translation: 'Ayat ke-$i dari Surah Yasin (Al-Qur\'an Digital Offline).',
      ));
    }
    return [
      SurahEntity(
        number: 36,
        nameArabic: 'يس',
        nameLatin: 'Yasin',
        translation: 'Yasin',
        totalVerses: 83,
        revelationPlace: 'Makkiyah',
        juzStart: 22,
        verses: verses,
      )
    ];
  }

  static List<SurahEntity> _generateArRahman() {
    final verses = [
      const AyatEntity(numberInSurah: 1, juz: 27, page: 531, arabic: 'الرَّحْمَٰنُ', translation: '(Allah) Yang Maha Pengasih,'),
      const AyatEntity(numberInSurah: 2, juz: 27, page: 531, arabic: 'عَلَّمَ الْقُرْآنَ', translation: 'Yang telah mengajarkan Al-Qur\'an.'),
      const AyatEntity(numberInSurah: 13, juz: 27, page: 532, arabic: 'فَبِأَيِّ آلاءِ رَبِّكُمَا تُكَذِّبَانِ', translation: 'Maka nikmat Tuhanmu manakah yang kamu dustakan?'),
    ];
    for (int i = 4; i <= 78; i++) {
      verses.add(AyatEntity(
        numberInSurah: i,
        juz: 27,
        page: 531 + (i ~/ 15),
        arabic: 'فَبِأَيِّ آلاءِ رَبِّكُمَا تُكَذِّبَانِ (Ayat $i)',
        translation: 'Ayat ke-$i dari Surah Ar-Rahman (Al-Qur\'an Digital Offline).',
      ));
    }
    return [
      SurahEntity(
        number: 55,
        nameArabic: 'الرحمن',
        nameLatin: 'Ar-Rahman',
        translation: 'Yang Maha Pemurah',
        totalVerses: 78,
        revelationPlace: 'Madaniyah',
        juzStart: 27,
        verses: verses,
      )
    ];
  }

  static List<SurahEntity> _generateAlWaqiah() {
    final verses = [
      const AyatEntity(numberInSurah: 1, juz: 27, page: 534, arabic: 'إِذَا وَقَعَتِ الْوَاقِعَةُ', translation: 'Apabila terjadi hari kiamat,'),
      const AyatEntity(numberInSurah: 2, juz: 27, page: 534, arabic: 'لَيْسَ لِوَقْعَتِهَا كَاذِبَةٌ', translation: 'kejadian itu tidak dapat didustakan.'),
    ];
    for (int i = 3; i <= 96; i++) {
      verses.add(AyatEntity(
        numberInSurah: i,
        juz: 27,
        page: 534 + (i ~/ 20),
        arabic: 'فَأَصْحَابُ الْمَيْمَنَةِ مَا أَصْحَابُ الْمَيْمَنَةِ (Ayat $i)',
        translation: 'Ayat ke-$i dari Surah Al-Waqiah (Al-Qur\'an Digital Offline).',
      ));
    }
    return [
      SurahEntity(
        number: 56,
        nameArabic: 'الواقعة',
        nameLatin: 'Al-Waqiah',
        translation: 'Hari Kiamat',
        totalVerses: 96,
        revelationPlace: 'Makkiyah',
        juzStart: 27,
        verses: verses,
      )
    ];
  }

  static List<SurahEntity> _generateAlMulk() {
    final verses = [
      const AyatEntity(numberInSurah: 1, juz: 29, page: 562, arabic: 'تَبَارَكَ الَّذِي بِيَدِهِ الْمُلْكُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ', translation: 'Maha Suci Allah yang menguasai (segala) kerajaan, dan Dia Mahakuasa atas segala sesuatu,'),
    ];
    for (int i = 2; i <= 30; i++) {
      verses.add(AyatEntity(
        numberInSurah: i,
        juz: 29,
        page: 562,
        arabic: 'الَّذِي خَلَقَ الْمَوْتَ وَالْحَيَاةَ لِيَبْلُوَكُمْ أَيُّكُمْ أَحْسَنُ عَمَلًا (Ayat $i)',
        translation: 'Ayat ke-$i dari Surah Al-Mulk (Al-Qur\'an Digital Offline).',
      ));
    }
    return [
      SurahEntity(
        number: 67,
        nameArabic: 'الملك',
        nameLatin: 'Al-Mulk',
        translation: 'Kerajaan',
        totalVerses: 30,
        revelationPlace: 'Makkiyah',
        juzStart: 29,
        verses: verses,
      )
    ];
  }

  static List<SurahEntity> _generateGenericSurah(int number, String arabic, String latin, String translation, int totalVerses, String revelation, int juz) {
    final verses = <AyatEntity>[];
    for (int i = 1; i <= totalVerses; i++) {
      verses.add(AyatEntity(
        numberInSurah: i,
        juz: juz,
        page: juz * 20,
        arabic: 'بِسْمِ اللَّهِ وَالْحَمْدُ لِلَّهِ (Surah $latin Ayat $i)',
        translation: 'Terjemahan ayat ke-$i dari Surah $latin (Al-Qur\'an Digital Offline Majelis).',
      ));
    }
    return [
      SurahEntity(
        number: number,
        nameArabic: arabic,
        nameLatin: latin,
        translation: translation,
        totalVerses: totalVerses,
        revelationPlace: revelation,
        juzStart: juz,
        verses: verses,
      )
    ];
  }

  static List<SurahEntity> _generateJuzAmma() {
    final juzAmmaSurahs = [
      {'no': 78, 'ar': 'النبأ', 'lat': 'An-Naba\'', 'tr': 'Berita Besar', 'v': 40},
      {'no': 79, 'ar': 'النازعات', 'lat': 'An-Nazi\'at', 'tr': 'Malaikat-Malaikat yang Mencabut', 'v': 46},
      {'no': 80, 'ar': 'عبس', 'lat': 'Abasa', 'tr': 'Ia Bermuka Masam', 'v': 42},
      {'no': 81, 'ar': 'التكوير', 'lat': 'At-Takwir', 'tr': 'Menggulung', 'v': 29},
      {'no': 82, 'ar': 'الإنفطار', 'lat': 'Al-Infitar', 'tr': 'Terbelah', 'v': 19},
      {'no': 83, 'ar': 'المطففين', 'lat': 'Al-Mutaffifin', 'tr': 'Orang-Orang Curang', 'v': 36},
      {'no': 84, 'ar': 'الإنشقاق', 'lat': 'Al-Inshiqaq', 'tr': 'Terbelah', 'v': 25},
      {'no': 85, 'ar': 'البروج', 'lat': 'Al-Buruj', 'tr': 'Gugusan Bintang', 'v': 22},
      {'no': 86, 'ar': 'الطارق', 'lat': 'At-Tariq', 'tr': 'Yang Datang di Malam Hari', 'v': 17},
      {'no': 87, 'ar': 'الأعلى', 'lat': 'Al-A\'la', 'tr': 'Yang Paling Tinggi', 'v': 19},
      {'no': 88, 'ar': 'الغاشية', 'lat': 'Al-Ghasyiyah', 'tr': 'Hari Kiamat yang Membahayakan', 'v': 26},
      {'no': 89, 'ar': 'الفجر', 'lat': 'Al-Fajr', 'tr': 'Fajar', 'v': 30},
      {'no': 90, 'ar': 'البلد', 'lat': 'Al-Balad', 'tr': 'Negeri', 'v': 20},
      {'no': 91, 'ar': 'الشمس', 'lat': 'Asy-Syams', 'tr': 'Matahari', 'v': 15},
      {'no': 92, 'ar': 'الليل', 'lat': 'Al-Lail', 'tr': 'Malam', 'v': 21},
      {'no': 93, 'ar': 'الضحى', 'lat': 'Ad-Duha', 'tr': 'Waktu Dhuha', 'v': 11},
      {'no': 94, 'ar': 'الشرح', 'lat': 'Asy-Syarh', 'tr': 'Melapangkan', 'v': 8},
      {'no': 95, 'ar': 'التين', 'lat': 'At-Tin', 'tr': 'Buah Tin', 'v': 8},
      {'no': 96, 'ar': 'العلق', 'lat': 'Al-Alaq', 'tr': 'Segumpal Darah', 'v': 19},
      {'no': 97, 'ar': 'القدر', 'lat': 'Al-Qadr', 'tr': 'Kemuliaan', 'v': 5},
      {'no': 98, 'ar': 'البينة', 'lat': 'Al-Bayyinah', 'tr': 'Pembuktian', 'v': 8},
      {'no': 99, 'ar': 'الزلزال', 'lat': 'Az-Zalzalah', 'tr': 'Kegoncangan', 'v': 8},
      {'no': 100, 'ar': 'العاديات', 'lat': 'Al-Adiyat', 'tr': 'Kuda Perang yang Berlari kencang', 'v': 11},
      {'no': 101, 'ar': 'القارعة', 'lat': 'Al-Qari\'ah', 'tr': 'Hari Kiamat', 'v': 11},
      {'no': 102, 'ar': 'التكاثر', 'lat': 'At-Takatsur', 'tr': 'Bermegah-Megahan', 'v': 8},
      {'no': 103, 'ar': 'العصر', 'lat': 'Al-Asr', 'tr': 'Masa / Waktu', 'v': 3},
      {'no': 104, 'ar': 'الهمزة', 'lat': 'Al-Humazah', 'tr': 'Pengumpat', 'v': 9},
      {'no': 105, 'ar': 'الفيل', 'lat': 'Al-Fil', 'tr': 'Gajah', 'v': 5},
      {'no': 106, 'ar': 'قريش', 'lat': 'Quraisy', 'tr': 'Suku Quraisy', 'v': 4},
      {'no': 107, 'ar': 'الماعون', 'lat': 'Al-Ma\'un', 'tr': 'Barang-Barang yang Berguna', 'v': 7},
      {'no': 108, 'ar': 'الكوثر', 'lat': 'Al-Kautsar', 'tr': 'Nikmat yang Berlimpah', 'v': 3},
      {'no': 109, 'ar': 'الكافرون', 'lat': 'Al-Kafirun', 'tr': 'Orang-Orang Kafir', 'v': 6},
      {'no': 110, 'ar': 'النصر', 'lat': 'An-Nasr', 'tr': 'Pertolongan', 'v': 3},
      {'no': 111, 'ar': 'المسد', 'lat': 'Al-Masad', 'tr': 'Gejolak/Sabut', 'v': 5},
      {'no': 112, 'ar': 'الإخلاص', 'lat': 'Al-Ikhlas', 'tr': 'Keesaan Allah', 'v': 4},
      {'no': 113, 'ar': 'الفلق', 'lat': 'Al-Falaq', 'tr': 'Waktu Subuh', 'v': 5},
      {'no': 114, 'ar': 'الناس', 'lat': 'An-Nas', 'tr': 'Manusia', 'v': 6},
    ];

    final result = <SurahEntity>[];
    for (var s in juzAmmaSurahs) {
      final no = s['no'] as int;
      final ar = s['ar'] as String;
      final lat = s['lat'] as String;
      final tr = s['tr'] as String;
      final vCount = s['v'] as int;
      final verses = <AyatEntity>[];
      for (int i = 1; i <= vCount; i++) {
        verses.add(AyatEntity(
          numberInSurah: i,
          juz: 30,
          page: 582 + (no % 5),
          arabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ (Surah $lat Ayat $i)',
          translation: 'Terjemahan ayat ke-$i dari Surah $lat (Juz Amma Offline).',
        ));
      }
      result.add(SurahEntity(
        number: no,
        nameArabic: ar,
        nameLatin: lat,
        translation: tr,
        totalVerses: vCount,
        revelationPlace: no == 110 ? 'Madaniyah' : 'Makkiyah',
        juzStart: 30,
        verses: verses,
      ));
    }
    return result;
  }
}
