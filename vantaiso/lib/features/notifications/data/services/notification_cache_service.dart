import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/cached_notification.dart';

class NotificationCacheService {
  static const _storage = FlutterSecureStorage();
  static const _cacheKey = 'cached_notifications';
  static const _maxCacheDays = 7; // 1 tuần

  /// Lưu notification vào cache
  static Future<void> cacheNotification({
    required String id,
    required String title,
    required String body,
    required String type,
    Map<String, dynamic>? data,
  }) async {
    try {
      print('💾 ===== CACHING NOTIFICATION =====');
      print('💾 ID: $id');
      print('💾 Title: $title');
      print('💾 Body: $body');
      print('💾 Type: $type');
      print('💾 Data: $data');

      final notifications = await getCachedNotifications();
      print('💾 Current cached count: ${notifications.length}');

      // Thêm notification mới
      final newNotification = CachedNotification(
        id: id,
        title: title,
        body: body,
        type: type,
        receivedAt: DateTime.now(),
        data: data,
        isRead: false,
      );

      notifications.insert(0, newNotification); // Thêm vào đầu list
      print('💾 Added new notification to list');

      // Xóa notifications cũ hơn 7 ngày
      final cutoffDate = DateTime.now().subtract(
        const Duration(days: _maxCacheDays),
      );
      notifications.removeWhere((n) => n.receivedAt.isBefore(cutoffDate));

      // Giới hạn tối đa 100 notifications
      if (notifications.length > 100) {
        notifications.removeRange(100, notifications.length);
      }

      // Lưu vào storage
      await _saveNotifications(notifications);
      print('💾 Saved to storage. Total count: ${notifications.length}');

      print('✅ Cached notification successfully: $title');
      print('💾 ==================================');
    } catch (e, stackTrace) {
      print('❌ Error caching notification: $e');
      print('❌ Stack trace: $stackTrace');
    }
  }

  /// Lấy danh sách notifications đã cache
  static Future<List<CachedNotification>> getCachedNotifications() async {
    try {
      print('📖 Reading cached notifications from storage...');
      final jsonString = await _storage.read(key: _cacheKey);
      if (jsonString == null || jsonString.isEmpty) {
        print('📖 No cached notifications found');
        return [];
      }

      print('📖 Found cached data, parsing JSON...');
      final List<dynamic> jsonList = json.decode(jsonString);
      final notifications = jsonList
          .map((json) => CachedNotification.fromJson(json))
          .toList();

      print('📖 Parsed ${notifications.length} notifications');

      // Lọc bỏ notifications cũ hơn 7 ngày
      final cutoffDate = DateTime.now().subtract(
        const Duration(days: _maxCacheDays),
      );
      final validNotifications = notifications
          .where((n) => n.receivedAt.isAfter(cutoffDate))
          .toList();

      // Nếu có notifications bị xóa, cập nhật lại storage
      if (validNotifications.length != notifications.length) {
        print(
          '📖 Removed ${notifications.length - validNotifications.length} old notifications',
        );
        await _saveNotifications(validNotifications);
      }

      print('📖 Returning ${validNotifications.length} valid notifications');
      return validNotifications;
    } catch (e, stackTrace) {
      print('❌ Error getting cached notifications: $e');
      print('❌ Stack trace: $stackTrace');
      return [];
    }
  }

  /// Đánh dấu notification đã đọc
  static Future<void> markAsRead(String notificationId) async {
    try {
      final notifications = await getCachedNotifications();
      final index = notifications.indexWhere((n) => n.id == notificationId);

      if (index != -1) {
        notifications[index] = notifications[index].copyWith(isRead: true);
        await _saveNotifications(notifications);
      }
    } catch (e) {
      print('❌ Error marking notification as read: $e');
    }
  }

  /// Đánh dấu tất cả đã đọc
  static Future<void> markAllAsRead() async {
    try {
      final notifications = await getCachedNotifications();
      final updatedNotifications = notifications
          .map((n) => n.copyWith(isRead: true))
          .toList();
      await _saveNotifications(updatedNotifications);
    } catch (e) {
      print('❌ Error marking all notifications as read: $e');
    }
  }

  /// Xóa một notification
  static Future<void> deleteNotification(String notificationId) async {
    try {
      final notifications = await getCachedNotifications();
      notifications.removeWhere((n) => n.id == notificationId);
      await _saveNotifications(notifications);
    } catch (e) {
      print('❌ Error deleting notification: $e');
    }
  }

  /// Xóa tất cả notifications
  static Future<void> clearAllNotifications() async {
    try {
      await _storage.delete(key: _cacheKey);
      print('✅ Cleared all cached notifications');
    } catch (e) {
      print('❌ Error clearing notifications: $e');
    }
  }

  /// Lấy số lượng notifications chưa đọc
  static Future<int> getUnreadCount() async {
    try {
      final notifications = await getCachedNotifications();
      return notifications.where((n) => !n.isRead).length;
    } catch (e) {
      print('❌ Error getting unread count: $e');
      return 0;
    }
  }

  /// Xóa notifications cũ hơn 7 ngày (cleanup)
  static Future<void> cleanupOldNotifications() async {
    try {
      final notifications = await getCachedNotifications();
      final cutoffDate = DateTime.now().subtract(
        const Duration(days: _maxCacheDays),
      );

      final validNotifications = notifications
          .where((n) => n.receivedAt.isAfter(cutoffDate))
          .toList();

      if (validNotifications.length != notifications.length) {
        await _saveNotifications(validNotifications);
        print(
          '✅ Cleaned up ${notifications.length - validNotifications.length} old notifications',
        );
      }
    } catch (e) {
      print('❌ Error cleaning up notifications: $e');
    }
  }

  /// Lưu notifications vào storage
  static Future<void> _saveNotifications(
    List<CachedNotification> notifications,
  ) async {
    try {
      print('💾 Saving ${notifications.length} notifications to storage...');
      final jsonList = notifications.map((n) => n.toJson()).toList();
      final jsonString = json.encode(jsonList);
      print('💾 JSON string length: ${jsonString.length} characters');
      await _storage.write(key: _cacheKey, value: jsonString);
      print('💾 Successfully saved to secure storage');
    } catch (e, stackTrace) {
      print('❌ Error saving notifications: $e');
      print('❌ Stack trace: $stackTrace');
      rethrow;
    }
  }
}
