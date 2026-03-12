import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../data/models/cached_notification.dart';
import '../../data/services/notification_cache_service.dart';
import '../../../../core/utils/navigation_service.dart';

// Provider để lấy danh sách notifications
final cachedNotificationsProvider = FutureProvider<List<CachedNotification>>((
  ref,
) async {
  return await NotificationCacheService.getCachedNotifications();
});

// Provider để lấy số lượng unread
final unreadCountProvider = FutureProvider<int>((ref) async {
  return await NotificationCacheService.getUnreadCount();
});

class NotificationsListPage extends ConsumerWidget {
  const NotificationsListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(cachedNotificationsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => NavigationService.navigateTo('/'),
        ),
        title: const Text('Thông báo'),
        centerTitle: true,
        actions: [
          // Nút đánh dấu tất cả đã đọc
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: () async {
              await NotificationCacheService.markAllAsRead();
              ref.invalidate(cachedNotificationsProvider);
              ref.invalidate(unreadCountProvider);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã đánh dấu tất cả là đã đọc')),
                );
              }
            },
            tooltip: 'Đánh dấu tất cả đã đọc',
          ),
          // Nút xóa tất cả
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Xóa tất cả thông báo'),
                  content: const Text(
                    'Bạn có chắc chắn muốn xóa tất cả thông báo?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Hủy'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text(
                        'Xóa',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await NotificationCacheService.clearAllNotifications();
                ref.invalidate(cachedNotificationsProvider);
                ref.invalidate(unreadCountProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã xóa tất cả thông báo')),
                  );
                }
              }
            },
            tooltip: 'Xóa tất cả',
          ),
        ],
      ),
      body: notificationsAsync.when(
        data: (notifications) {
          if (notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Chưa có thông báo nào',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(cachedNotificationsProvider);
            },
            child: ListView.separated(
              itemCount: notifications.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return _NotificationTile(
                  notification: notification,
                  onTap: () async {
                    // Đánh dấu đã đọc
                    await NotificationCacheService.markAsRead(notification.id);
                    ref.invalidate(cachedNotificationsProvider);
                    ref.invalidate(unreadCountProvider);

                    // Navigate dựa trên type
                    if (context.mounted) {
                      _handleNotificationTap(context, notification);
                    }
                  },
                  onDelete: () async {
                    await NotificationCacheService.deleteNotification(
                      notification.id,
                    );
                    ref.invalidate(cachedNotificationsProvider);
                    ref.invalidate(unreadCountProvider);
                  },
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Lỗi: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(cachedNotificationsProvider),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleNotificationTap(
    BuildContext context,
    CachedNotification notification,
  ) {
    final type = notification.type;
    final data = notification.data ?? {};
    final planId = data['planId']?.toString();
    final vehicleId = data['vehicleId']?.toString();

    Navigator.pop(context); // Close notifications page

    // Navigate based on notification type
    switch (type) {
      case 'PLAN_ACCEPTED':
      case 'PLAN_REJECTED':
        if (planId != null) {
          NavigationService.navigateTo('/plans/$planId');
        }
        break;
      case 'REGISTRATION_EXPIRY':
        if (vehicleId != null) {
          NavigationService.navigateTo('/vehicles/$vehicleId');
        }
        break;
      case 'PREMIUM_ACTIVATED':
        NavigationService.navigateTo('/profile');
        break;
      default:
        break;
    }
  }
}

class _NotificationTile extends StatelessWidget {
  final CachedNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Xóa thông báo'),
            content: const Text('Bạn có chắc chắn muốn xóa thông báo này?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Xóa', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete(),
      child: ListTile(
        leading: _buildNotificationIcon(notification.type, notification.isRead),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: notification.isRead
                ? FontWeight.normal
                : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              notification.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              _formatDate(notification.receivedAt),
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        trailing: notification.isRead
            ? null
            : Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
        onTap: onTap,
        tileColor: notification.isRead ? null : Colors.blue.withOpacity(0.05),
      ),
    );
  }

  Widget _buildNotificationIcon(String type, bool isRead) {
    IconData icon;
    Color color;

    switch (type) {
      case 'PLAN_ACCEPTED':
        icon = Icons.check_circle;
        color = Colors.green;
        break;
      case 'PLAN_REJECTED':
        icon = Icons.cancel;
        color = Colors.red;
        break;
      case 'REGISTRATION_EXPIRY':
        icon = Icons.warning;
        color = Colors.orange;
        break;
      case 'PREMIUM_ACTIVATED':
        icon = Icons.star;
        color = Colors.amber;
        break;
      default:
        icon = Icons.notifications;
        color = Colors.blue;
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withOpacity(isRead ? 0.15 : 0.2),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Vừa xong';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} phút trước';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} giờ trước';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ngày trước';
    } else {
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    }
  }
}
