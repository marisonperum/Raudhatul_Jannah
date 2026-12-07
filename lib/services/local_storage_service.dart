// ============================================================================
// LOCAL STORAGE SERVICE — preferensi ringan + data sensitif
// ============================================================================
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferensi non-sensitif (tema, onboarding, dsb.) — SharedPreferences.
class LocalStorageService {
  LocalStorageService._();

  static const String _keyOnboardingDone = 'onboarding_done';
  static const String _keyThemeMode = 'theme_mode';

  static SharedPreferences? _prefs;
  static const FlutterSecureStorage _secure = FlutterSecureStorage();

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    final p = _prefs;
    if (p == null) {
      throw StateError('LocalStorageService.init() belum dipanggil.');
    }
    return p;
  }

  // --- Onboarding ------------------------------------------------------------
  static bool get isOnboardingDone => prefs.getBool(_keyOnboardingDone) ?? false;
  static Future<void> setOnboardingDone() =>
      prefs.setBool(_keyOnboardingDone, true);

  // --- Tema ------------------------------------------------------------------
  static String get themeMode => prefs.getString(_keyThemeMode) ?? 'system';
  static Future<void> setThemeMode(String mode) =>
      prefs.setString(_keyThemeMode, mode);

  // --- PDF Reader Last Read Page --------------------------------------------
  static int getPdfLastPage(String bookId) {
    try {
      return prefs.getInt('pdf_page_$bookId') ?? 1;
    } catch (_) {
      return 1;
    }
  }

  static Future<void> setPdfLastPage(String bookId, int page) async {
    try {
      await prefs.setInt('pdf_page_$bookId', page);
    } catch (_) {}
  }

  // --- Data sensitif (token, dsb.) — Secure Storage ---------------------------
  static Future<String?> readSecure(String key) => _secure.read(key: key);
  static Future<void> writeSecure(String key, String value) =>
      _secure.write(key: key, value: value);
  static Future<void> deleteSecure(String key) => _secure.delete(key: key);
}
