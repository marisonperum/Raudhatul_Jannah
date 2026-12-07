import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/quran_repository_impl.dart';
import '../domain/entities/quran_entity.dart';

final quranRepositoryProvider = Provider<QuranRepository>((ref) {
  return QuranRepository();
});

final surahsProvider = Provider<List<SurahEntity>>((ref) {
  final repo = ref.watch(quranRepositoryProvider);
  return repo.getSurahs();
});

final quranSearchQueryProvider = StateProvider<String>((ref) => '');

// Theme Mode Provider for Quran Reading ('light', 'dark', 'sepia')
final quranThemeModeProvider = StateProvider<String>((ref) => 'light');

// Settings Notifier
class QuranSettingsNotifier extends StateNotifier<AsyncValue<QuranSettingsEntity>> {
  final QuranRepository _repo;

  QuranSettingsNotifier(this._repo) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final settings = await _repo.loadSettings();
      state = AsyncValue.data(settings);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateSettings(QuranSettingsEntity newSettings) async {
    state = AsyncValue.data(newSettings);
    await _repo.saveSettings(newSettings);
  }
}

final quranSettingsProvider = StateNotifierProvider<QuranSettingsNotifier, AsyncValue<QuranSettingsEntity>>((ref) {
  final repo = ref.watch(quranRepositoryProvider);
  return QuranSettingsNotifier(repo);
});

// Bookmarks Notifier
class BookmarksNotifier extends StateNotifier<AsyncValue<List<BookmarkQuranEntity>>> {
  final QuranRepository _repo;

  BookmarksNotifier(this._repo) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final list = await _repo.loadBookmarks();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addBookmark(BookmarkQuranEntity bookmark) async {
    await _repo.saveBookmark(bookmark);
    await load();
  }

  Future<void> removeBookmark(int surahNumber, int startVerse) async {
    await _repo.removeBookmark(surahNumber, startVerse);
    await load();
  }
}

final bookmarksProvider = StateNotifierProvider<BookmarksNotifier, AsyncValue<List<BookmarkQuranEntity>>>((ref) {
  final repo = ref.watch(quranRepositoryProvider);
  return BookmarksNotifier(repo);
});

// Favorites Notifier
class FavoriteSurahsNotifier extends StateNotifier<AsyncValue<List<int>>> {
  final QuranRepository _repo;

  FavoriteSurahsNotifier(this._repo) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final favs = await _repo.loadFavoriteSurahs();
      state = AsyncValue.data(favs);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggle(int surahNumber) async {
    await _repo.toggleFavoriteSurah(surahNumber);
    await load();
  }
}

final favoriteSurahsProvider = StateNotifierProvider<FavoriteSurahsNotifier, AsyncValue<List<int>>>((ref) {
  final repo = ref.watch(quranRepositoryProvider);
  return FavoriteSurahsNotifier(repo);
});

// Last Read Global Provider
final lastReadGlobalProvider = FutureProvider<LastReadQuranEntity?>((ref) async {
  final repo = ref.watch(quranRepositoryProvider);
  return await repo.loadLastReadGlobal();
});

// Last Read Per Surah Provider
final lastReadPerSurahProvider = FutureProvider.family<LastReadQuranEntity?, int>((ref, surahNumber) async {
  final repo = ref.watch(quranRepositoryProvider);
  return await repo.loadLastReadPerSurah(surahNumber);
});
