// ============================================================================
// DEVELOPER FCM DEBUG CENTER — Alat Diagnostik Perangkat & Notifikasi Sederhana
// ============================================================================
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:appwrite/appwrite.dart';

import '../core/constants/app_config.dart';
import '../services/appwrite_service.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/auth/domain/entities/user_entity.dart';

class NotificationDebugScreen extends ConsumerStatefulWidget {
  const NotificationDebugScreen({super.key});

  @override
  ConsumerState<NotificationDebugScreen> createState() => _NotificationDebugScreenState();
}

class _NotificationDebugScreenState extends ConsumerState<NotificationDebugScreen> {
  bool _isLoading = false;

  // Audit State
  bool _firebaseInit = false;
  bool _permissionGranted = false;
  bool _tokenGenerated = false;
  bool _appwriteAuth = false;
  bool _tokenSynced = false;

  // Details
  String? _fcmToken;
  String _lastError = 'No Errors Detected';
  String _lastAuditTime = '-';

  // Device Info
  String _deviceBrand = '-';
  String _deviceModel = '-';
  String _androidVersion = '-';
  String _sdkVersion = '-';
  String _appVersion = '-';
  String _buildNumber = '-';
  bool _internetConnected = false;

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _initLocalNotifs();
    _runAudit();
  }

  Future<void> _initLocalNotifs() async {
    const AndroidInitializationSettings initAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings = InitializationSettings(android: initAndroid);
    await _localNotifications.initialize(settings: initSettings);
  }

  Future<void> _runAudit() async {
    setState(() {
      _isLoading = true;
      _lastError = 'No Errors Detected';
    });

    try {
      // 1. Device & Internet Info
      try {
        final pkg = await PackageInfo.fromPlatform();
        _appVersion = pkg.version;
        _buildNumber = pkg.buildNumber;
        if (!kIsWeb && Platform.isAndroid) {
          final info = await DeviceInfoPlugin().androidInfo;
          _deviceBrand = info.brand;
          _deviceModel = info.model;
          _androidVersion = info.version.release;
          _sdkVersion = info.version.sdkInt.toString();
        }
        final conn = await Connectivity().checkConnectivity();
        _internetConnected = !conn.contains(ConnectivityResult.none);
      } catch (e) {
        _lastError = 'Device/Internet Error: $e';
      }

      // 2. Firebase Initialization
      try {
        _firebaseInit = Firebase.apps.isNotEmpty;
        if (!_firebaseInit) {
          _lastError = 'Firebase not initialized';
        }
      } catch (e) {
        _firebaseInit = false;
        _lastError = 'Firebase Init Exception: $e';
      }

      // 3. Notification Permission
      try {
        if (_firebaseInit) {
          final settings = await FirebaseMessaging.instance.getNotificationSettings();
          _permissionGranted = settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;
          if (!_permissionGranted) {
            _lastError = 'Notification permission denied or not determined';
          }
        }
      } catch (e) {
        _permissionGranted = false;
        _lastError = 'Permission Exception: $e';
      }

      // 4. FCM Token Generation
      try {
        if (_firebaseInit && _permissionGranted) {
          _fcmToken = await FirebaseMessaging.instance.getToken();
          _tokenGenerated = _fcmToken != null && _fcmToken!.isNotEmpty;
          if (!_tokenGenerated) {
            _lastError = 'FCM Token is null or empty';
          }
        }
      } catch (e) {
        _tokenGenerated = false;
        _lastError = 'FCM Token Exception: $e';
      }

      // 5. Appwrite Auth Session
      String userId = '-';
      try {
        final account = Account(AppwriteService.client);
        final user = await account.get();
        userId = user.$id;
        _appwriteAuth = true;
      } catch (e) {
        _appwriteAuth = false;
        _lastError = 'Appwrite Auth Exception: $e';
      }

      // 6. Token Sync to Appwrite DB
      try {
        if (_appwriteAuth && _tokenGenerated && userId != '-') {
          final tables = TablesDB(AppwriteService.client);
          final res = await tables.listRows(
            databaseId: AppConfig.appwriteDatabaseId,
            tableId: AppConfig.colUserProfiles,
            queries: [Query.equal('user_id', userId), Query.limit(1)],
          );
          if (res.total > 0) {
            final dbToken = (res.rows.first.data['fcm_token'] ?? '').toString();
            _tokenSynced = dbToken.isNotEmpty && dbToken == _fcmToken;
            if (!_tokenSynced) {
              _lastError = dbToken.isEmpty
                  ? 'FCM Token is missing in user_profiles DB'
                  : 'FCM Token mismatch in user_profiles DB';
            }
          } else {
            _tokenSynced = false;
            _lastError = 'User profile row not found in Appwrite DB';
          }
        }
      } catch (e) {
        _tokenSynced = false;
        _lastError = 'Token Sync Exception: $e';
      }

      _lastAuditTime = DateTime.now().toLocal().toString().substring(0, 19);
    } catch (e) {
      _lastError = 'General Audit Exception: $e';
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendTestLocalNotif() async {
    try {
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'majelis_notifications',
        'Raudhatul Jannah Notifications',
        channelDescription: 'Notifikasi penting Majelis Ta\'lim',
        importance: Importance.max,
        priority: Priority.high,
      );
      const NotificationDetails details = NotificationDetails(android: androidDetails);
      await _localNotifications.show(
        id: 0,
        title: 'Debug Test',
        body: 'Local Notification Berhasil',
        notificationDetails: details,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Local Notification Sent Successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Failed to send local notification: $e')),
        );
      }
    }
  }

  Future<void> _syncTokenNow() async {
    final token = _fcmToken;
    if (token == null || token.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('❌ FCM Token belum tersedia')),
        );
      }
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).saveFcmToken(token);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ FCM Token berhasil disinkronkan ke DB')),
        );
      }
      await _runAudit();
    } catch (e) {
      if (mounted) {
        setState(() {
          _lastError = 'Manual Sync Error: $e';
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Gagal sync FCM Token: $e')),
        );
      }
    }
  }

  bool get _isDeviceReady {
    return _firebaseInit && _permissionGranted && _tokenGenerated && _appwriteAuth && _tokenSynced;
  }

  @override
  Widget build(BuildContext context) {
    // Security check: super_admin only
    final authState = ref.watch(authStateProvider).valueOrNull;
    if (authState == null || authState.role != UserRole.superAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
      return const Scaffold(body: Center(child: Text('Access Denied: Super Admin Only')));
    }

    final ready = _isDeviceReady;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Developer FCM Debug'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _isLoading ? null : _runAudit,
            tooltip: 'Refresh Audit',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _runAudit,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // STATUS BANNER (READY / NOT READY)
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              color: ready ? Colors.teal.shade50 : Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Device Status:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        ready ? 'DEVICE READY FOR PUSH ✅' : 'DEVICE NOT READY ❌',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: ready ? Colors.teal.shade900 : Colors.red.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // GREEN SUCCESS BANNER IF ALL CHECKS SUCCESS
            if (ready) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.teal,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: Colors.white),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'READY TO RECEIVE PUSH NOTIFICATION',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // CARD 1: FCM & APPWRITE AUDIT STATE (With Token Preview & Last Audit Time)
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '1. FCM & Appwrite Audit State',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Last Audit: $_lastAuditTime',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 6),
                    const Divider(),
                    _statusRow('Firebase Initialized', _firebaseInit),
                    _statusRow('FCM Token Available', _tokenGenerated),
                    _statusRow('Notification Permission', _permissionGranted),
                    _statusRow('Appwrite Session Active', _appwriteAuth),
                    _statusRow('Token Synced to DB', _tokenSynced),
                    const SizedBox(height: 8),
                    _infoRow(
                      'Token Preview',
                      _fcmToken != null && _fcmToken!.isNotEmpty
                          ? (_fcmToken!.length > 24
                              ? '${_fcmToken!.substring(0, 24)}...'
                              : _fcmToken!)
                          : 'None',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // CARD 2: FLOW CHECKLIST STATUS
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('2. Flow Checklist Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const Divider(),
                    _checkItem('Step 1: Firebase Initialization', _firebaseInit),
                    _checkItem('Step 2: Notification Permission', _permissionGranted),
                    _checkItem('Step 3: FCM Token Generation', _tokenGenerated),
                    _checkItem('Step 4: Appwrite Authentication', _appwriteAuth),
                    _checkItem('Step 5: Database Token Sync', _tokenSynced),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // CARD 3: LAST ERROR / EXCEPTION (With COPY ERROR button)
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              color: _lastError == 'No Errors Detected' ? Colors.teal.shade50 : Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text('3. Last Error / Exception', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 8),
                        if (_lastError != 'No Errors Detected')
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red.shade900,
                              side: BorderSide(color: Colors.red.shade300),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: _lastError));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Error copied to clipboard')),
                              );
                            },
                            icon: const Icon(Icons.copy_rounded, size: 14),
                            label: const Text('COPY ERROR', style: TextStyle(fontSize: 11)),
                          ),
                      ],
                    ),
                    const Divider(),
                    Text(
                      _lastError,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _lastError == 'No Errors Detected' ? Colors.teal.shade900 : Colors.red.shade900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // CARD 4: DEVICE INFORMATION
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('4. Device Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const Divider(),
                    _infoRow('Brand', _deviceBrand),
                    _infoRow('Model', _deviceModel),
                    _infoRow('Android Version', _androidVersion),
                    _infoRow('SDK Version', _sdkVersion),
                    _infoRow('App Version', _appVersion),
                    _infoRow('Build Number', _buildNumber),
                    _infoRow('Internet', _internetConnected ? '✅ Connected' : '❌ Disconnected'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // CARD 5: ACTION BUTTONS
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('5. Action Buttons', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const Divider(),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _runAudit,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Refresh Diagnostics'),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: (_isLoading || _fcmToken == null || _fcmToken!.isEmpty) ? null : _syncTokenNow,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.teal.shade700, foregroundColor: Colors.white),
                      icon: const Icon(Icons.cloud_upload_rounded),
                      label: const Text('Sync FCM Token to DB'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _fcmToken == null ? null : () {
                        Clipboard.setData(ClipboardData(text: _fcmToken!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('FCM Token copied to clipboard')),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded),
                      label: const Text('Copy FCM Token'),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: _sendTestLocalNotif,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white),
                      icon: const Icon(Icons.notifications_active_rounded),
                      label: const Text('Send Test Local Notification'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusRow(String label, bool status) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
          const SizedBox(width: 8),
          Text(status ? '✅ YES' : '❌ NO', style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _checkItem(String title, bool success) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w500))),
          const SizedBox(width: 8),
          Text(success ? '✅ Success' : '❌ Failed', style: TextStyle(fontWeight: FontWeight.bold, color: success ? Colors.teal : Colors.red)),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
