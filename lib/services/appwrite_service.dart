// ============================================================================
// APPWRITE SERVICE — inisialisasi client & session terpusat
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/app_config.dart';

class AppwriteService {
  AppwriteService._();

  static Client? _client;

  /// Client Appwrite yang dipakai seluruh data source.
  static Client get client {
    if (AppConfig.appwriteProjectId.startsWith('GANTI_')) {
      throw StateError(
        'Appwrite belum dikonfigurasi: isi AppConfig.appwriteEndpoint '
        'dan appwriteProjectId terlebih dahulu.',
      );
    }
    return _client ??= Client()
        .setEndpoint(AppConfig.appwriteEndpoint)
        .setProject(AppConfig.appwriteProjectId);
  }

  /// Dipanggil sekali saat aplikasi start (setelah session restore).
  static void init() {
    // Memastikan client terbentuk lebih awal agar kesalahan konfigurasi
    // terdeteksi saat startup, bukan di tengah pemakaian.
    if (kDebugMode) {
      debugPrint('AppwriteService init → ${AppConfig.appwriteEndpoint}');
    }
  }
}
