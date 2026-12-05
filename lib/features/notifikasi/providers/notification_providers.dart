// ============================================================================
// PROVIDERS — notifikasi (inbox pribadi)
// ============================================================================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/repositories/notification_repository_impl.dart';
import '../domain/entities/notification_entity.dart';

final notificationRepositoryProvider = Provider<NotificationRepositoryImpl>((ref) {
  return NotificationRepositoryImpl();
});

/// Inbox hanya dimuat saat user sudah login.
final notificationsProvider =
    FutureProvider.autoDispose<List<NotificationItem>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return const [];
  return ref.watch(notificationRepositoryProvider).getNotifications();
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsProvider).valueOrNull ?? const [];
  return list.where((n) => !n.isRead).length;
});
