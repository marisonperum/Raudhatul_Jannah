// ============================================================================
// USER PROTECTION SERVICE — Global User Lifecycle & Security Guard
// ============================================================================
import 'package:flutter/foundation.dart';
import 'package:appwrite/appwrite.dart';

import '../constants/app_config.dart';
import '../../services/appwrite_service.dart';
import '../../services/fcm_service.dart';

class UserProtectionService {
  UserProtectionService._();

  static final TablesDB _tables = TablesDB(AppwriteService.client);

  /// Hitung statistik ketergantungan user (Donasi, Kas, Vote, Agenda, Notifikasi)
  static Future<Map<String, int>> getUserImpactMetrics(String userId) async {
    final metrics = <String, int>{};
    try {
      // 1. Donations created by user
      final donations = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colDonations,
        queries: [Query.equal('created_by', userId)],
      );
      metrics['Donasi'] = donations.total;

      // 2. Cash transactions created by user
      final cash = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colCashTransactions,
        queries: [Query.equal('created_by', userId)],
      );
      metrics['Kas'] = cash.total;

      // 3. Poll votes by user
      final votes = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colPollVotes,
        queries: [Query.equal('user_id', userId)],
      );
      metrics['Vote'] = votes.total;

      // 4. Event registrations by user
      final regs = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colEventRegistrations,
        queries: [Query.equal('user_id', userId)],
      );
      metrics['Registrasi Agenda'] = regs.total;

      // 5. Notifications for user
      final notifs = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colNotifications,
        queries: [Query.equal('user_id', userId)],
      );
      metrics['Notifikasi'] = notifs.total;
    } catch (e) {
      debugPrint('Error getting user impact metrics for $userId: $e');
    }
    return metrics;
  }

  /// Hide user profile (is_hidden = true)
  static Future<void> hideUser(String profileRowId, String adminUserId) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await _tables.updateRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: AppConfig.colUserProfiles,
      rowId: profileRowId,
      data: {
        'is_hidden': true,
        'deleted_at': now,
        'deleted_by': adminUserId,
      },
    );
  }

  /// Suspend user (status = 'suspended'), force logout & clean FCM token
  static Future<void> suspendUser(String profileRowId, String adminUserId) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await _tables.updateRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: AppConfig.colUserProfiles,
      rowId: profileRowId,
      data: {
        'status': 'suspended',
        'fcm_token': '', // Clear FCM token so device stops receiving push
        'deleted_at': now,
        'deleted_by': adminUserId,
      },
    );
    try {
      await FcmService.unsubscribeAll();
    } catch (_) {}
  }

  /// Restore user (status = 'aktif', is_hidden = false)
  static Future<void> restoreUser(String profileRowId) async {
    await _tables.updateRow(
      databaseId: AppConfig.appwriteDatabaseId,
      tableId: AppConfig.colUserProfiles,
      rowId: profileRowId,
      data: {
        'status': 'aktif',
        'is_hidden': false,
        'deleted_at': null,
        'deleted_by': '',
      },
    );
  }

  // NOTE: STRICTLY NO deleteUser() method exists or is permitted in UserProtectionService.
}
