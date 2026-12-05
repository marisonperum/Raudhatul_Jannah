// ============================================================================
// NOTIFICATION REPOSITORY — data layer (inbox pribadi user)
// ============================================================================
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../../../../core/constants/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../services/appwrite_service.dart';
import '../../domain/entities/notification_entity.dart';

class NotificationRepositoryImpl {
  final TablesDB _tables;

  NotificationRepositoryImpl({TablesDB? tables})
      : _tables = tables ?? TablesDB(AppwriteService.client);

  Future<List<NotificationItem>> getNotifications({int limit = 50}) async {
    try {
      final result = await _tables.listRows(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colNotifications,
        queries: [Query.orderDesc('created_at'), Query.limit(limit)],
      );
      return result.rows.map(_fromRow).toList();
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memuat notifikasi.',
        code: e.type,
      );
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _tables.updateRow(
        databaseId: AppConfig.appwriteDatabaseId,
        tableId: AppConfig.colNotifications,
        rowId: id,
        data: {'is_read': true},
      );
    } on AppwriteException catch (e) {
      throw ServerFailure(
        e.message ?? 'Gagal memperbarui notifikasi.',
        code: e.type,
      );
    }
  }

  Future<void> markAllAsRead(List<NotificationItem> unread) async {
    final ids = unread.where((item) => !item.isRead).map((item) => item.id);
    await Future.wait(ids.map(markAsRead));
  }

  static NotificationItem _fromRow(models.Row row) {
    final d = row.data;
    return NotificationItem(
      id: row.$id,
      title: d['title'] as String? ?? '',
      message: d['message'] as String? ?? '',
      type: d['type'] as String? ?? 'sistem',
      referenceId: d['reference_id'] as String? ?? '',
      isRead: d['is_read'] as bool? ?? false,
      createdAt: DateTime.tryParse(d['created_at'] as String? ?? '') ??
          DateTime.now().toUtc(),
    );
  }
}
