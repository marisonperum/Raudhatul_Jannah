import 'package:flutter/material.dart';
import '../widgets/nav_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../features/notifikasi/domain/entities/notification_entity.dart';
import '../features/notifikasi/providers/notification_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav_bar.dart';

class NotifikasiScreen extends ConsumerWidget {
  const NotifikasiScreen({super.key});

  String _formatTime(DateTime utc) {
    final local = utc.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    const day = Duration(days: 1);
    if (local.isAfter(today)) {
      return DateFormat('HH:mm').format(local);
    } else if (local.isAfter(today.subtract(day))) {
      return 'Kemarin, ${DateFormat('HH:mm').format(local)}';
    }
    return DateFormat('dd MMM yyyy').format(local);
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'kajian':
        return Icons.event_available_rounded;
      case 'kas':
        return Icons.account_balance_wallet_rounded;
      case 'pengumuman':
        return Icons.campaign_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  Future<void> _markRead(BuildContext context, WidgetRef ref, NotificationItem item) async {
    if (item.isRead) return;
    try {
      await ref.read(notificationRepositoryProvider).markAsRead(item.id);
      ref.invalidate(notificationsProvider);
      ref.invalidate(unreadNotificationsCountProvider);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memperbarui notifikasi.')),
        );
      }
    }
  }

  Future<void> _markAllRead(BuildContext context, WidgetRef ref, List<NotificationItem> unread) async {
    try {
      await ref.read(notificationRepositoryProvider).markAllAsRead(unread);
      ref.invalidate(notificationsProvider);
      ref.invalidate(unreadNotificationsCountProvider);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menandai semua dibaca.')),
        );
      }
    }
  }

  Widget _itemCard(BuildContext context, WidgetRef ref, NotificationItem n) {
    final isNew = !n.isRead;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        onTap: () async {
          await _markRead(context, ref, n);
          // Notifikasi pengumuman membuka daftar pengumuman.
          if (n.type == 'pengumuman' && context.mounted) {
            context.push('/pengumuman');
          }
        },
        leading: CircleAvatar(
          backgroundColor:
              (isNew ? AppColors.emeraldPrimary : Colors.grey).withValues(alpha: 0.15),
          child: Icon(
            _iconForType(n.type),
            color: isNew ? AppColors.emeraldPrimary : Colors.grey,
          ),
        ),
        title: Text(
          n.title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text('${n.message}\n${_formatTime(n.createdAt)}'),
        ),
        isThreeLine: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncNotifications = ref.watch(notificationsProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return Scaffold(
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 2),
      appBar: AppBar(
        title: const Text('Pusat Notifikasi'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => smartBack(context),
        ),
        actions: [
          if (unreadCount > 0)
            TextButton.icon(
              onPressed: () {
                final list =
                    asyncNotifications.valueOrNull ?? const <NotificationItem>[];
                _markAllRead(
                  context,
                  ref,
                  list.where((n) => !n.isRead).toList(growable: false),
                );
              },
              icon: const Icon(Icons.done_all_rounded, size: 18),
              label: const Text('Tandai semua dibaca'),
            ),
        ],
      ),
      body: asyncNotifications.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.emeraldPrimary),
        ),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off_rounded,
                    size: 48, color: AppColors.textSecondary),
                const SizedBox(height: 12),
                const Text(
                  'Gagal memuat notifikasi.',
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => ref.invalidate(notificationsProvider),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
        data: (notifications) {
          final unread =
              notifications.where((n) => !n.isRead).toList(growable: false);
          final read =
              notifications.where((n) => n.isRead).toList(growable: false);
          if (notifications.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada notifikasi',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(notificationsProvider),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
            children: [
              if (unread.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Belum Dibaca',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.emeraldPrimary,
                    ),
                  ),
                ),
                for (final n in unread) _itemCard(context, ref, n),
              ],
              if (read.isNotEmpty) ...[
                Padding(
                  padding: EdgeInsets.only(
                      top: unread.isEmpty ? 0 : 8, bottom: 8),
                  child: const Text(
                    'Terbaru',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                for (final n in read) _itemCard(context, ref, n),
              ],
            ],
            ),
          );
        },
      ),
    );
  }
}
