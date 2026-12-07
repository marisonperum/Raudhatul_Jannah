// ============================================================================
// FCM SERVICE — registrasi token & handler push notification
// ============================================================================
// AKTIFKAN setelah google-services.json tersimpan di android/app/ dan
// Firebase.initializeApp() dipanggil di main.dart.
// ============================================================================
import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/app_config.dart';

class FcmService {
  FcmService._();

  static StreamSubscription<String>? _tokenRefreshSubscription;

  static FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  /// Meminta izin notifikasi dan mengambil token perangkat.
  /// Mengembalikan null bila izin ditolak atau token gagal diambil.
  static Future<String?> requestPermissionAndGetToken() async {
    try {
      if (Firebase.apps.isEmpty) return null;
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus != AuthorizationStatus.authorized &&
          settings.authorizationStatus != AuthorizationStatus.provisional) {
        return null;
      }
      final token = await _messaging.getToken();
      debugPrint('FCM TOKEN: $token');
      return token;
    } catch (e) {
      debugPrint('FCM token gagal diambil: $e');
      return null;
    }
  }

  /// Subscribe topic sesuai role user.
  static Future<void> subscribeTopics(List<String> topics) async {
    if (Firebase.apps.isEmpty) return;
    for (final topic in topics) {
      await _messaging.subscribeToTopic(topic);
    }
  }

  /// Bersihkan semua topic saat logout.
  static Future<void> unsubscribeAll() async {
    if (Firebase.apps.isEmpty) return;
    await _messaging.unsubscribeFromTopic(AppConfig.fcmTopicAll);
    await _messaging.unsubscribeFromTopic(AppConfig.fcmTopicPengurus);
    await _messaging.unsubscribeFromTopic(AppConfig.fcmTopicKetua);
  }

  /// Listener perubahan token (rotasi otomatis oleh FCM).
  static void onTokenRefresh(void Function(String token) callback) {
    if (Firebase.apps.isEmpty || _tokenRefreshSubscription != null) return;
    _tokenRefreshSubscription =
        FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      debugPrint('FCM REFRESH TOKEN: $token');
      callback(token);
    });
  }

  /// Handler ketukan notifikasi saat aplikasi di background atau ditutup (terminated).
  static Future<void> setupNotificationClickHandlers(
    void Function(RemoteMessage message) onNotificationTap,
  ) async {
    try {
      if (Firebase.apps.isEmpty) return;
      // 1. Ketukan notifikasi saat aplikasi mati/terminated
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        onNotificationTap(initialMessage);
      }

      // 2. Ketukan notifikasi saat aplikasi di background
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        onNotificationTap(message);
      });
    } catch (e) {
      debugPrint('Error setup NotificationClickHandlers: $e');
    }
  }
}
