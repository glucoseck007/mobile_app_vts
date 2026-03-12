import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import './notification_integration_service.dart';

/// Service để restore notifications sau khi thiết bị khởi động lại
class NotificationBootService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _needsRestoreKey = 'needs_notification_restore';
  static const String _lastBootTimeKey = 'last_boot_time';
  static const String _lastRestoreTimeKey = 'last_restore_time';

  /// Kiểm tra và restore notifications nếu cần
  static Future<void> checkAndRestoreNotifications(WidgetRef ref) async {
    try {
      print('🔍 Checking if notification restoration is needed...');

      final needsRestoreStr = await _storage.read(key: _needsRestoreKey);
      final lastBootTimeStr = await _storage.read(key: _lastBootTimeKey);
      final lastRestoreTimeStr = await _storage.read(key: _lastRestoreTimeKey);

      final needsRestore = needsRestoreStr == 'true';
      final lastBootTime = int.tryParse(lastBootTimeStr ?? '0') ?? 0;
      final lastRestoreTime = int.tryParse(lastRestoreTimeStr ?? '0') ?? 0;

      print('   Needs restore: $needsRestore');
      print('   Last boot: ${_formatTimestamp(lastBootTime)}');
      print('   Last restore: ${_formatTimestamp(lastRestoreTime)}');

      // Nếu cần restore và chưa restore sau lần boot gần nhất
      if (needsRestore && lastBootTime > lastRestoreTime) {
        print('🔄 Device was rebooted - Starting notification restoration...');

        // Restore all notifications
        final integrationService = ref.read(
          notificationIntegrationServiceProvider,
        );
        await integrationService.scheduleAllUserNotifications(ref);

        // Đánh dấu đã restore
        await _storage.write(key: _needsRestoreKey, value: 'false');
        await _storage.write(
          key: _lastRestoreTimeKey,
          value: DateTime.now().millisecondsSinceEpoch.toString(),
        );

        print('✅ Notifications restored successfully after device boot');
      } else if (!needsRestore) {
        print('ℹ️  No restoration needed - Device has not been rebooted');
      } else {
        print('ℹ️  Notifications already restored after last boot');
      }
    } catch (e, stackTrace) {
      print('❌ Error during notification restoration: $e');
      print('Stack trace: $stackTrace');
    }
  }

  /// Set flag để restore notifications (được gọi từ Dart khi detect boot)
  static Future<void> markNeedsRestore() async {
    try {
      await _storage.write(key: _needsRestoreKey, value: 'true');
      await _storage.write(
        key: _lastBootTimeKey,
        value: DateTime.now().millisecondsSinceEpoch.toString(),
      );
      print('🔔 Marked notifications for restoration');
    } catch (e) {
      print('❌ Error marking for restoration: $e');
    }
  }

  /// Kiểm tra xem có cần restore không (để hiển thị trong UI)
  static Future<bool> needsRestore() async {
    try {
      final value = await _storage.read(key: _needsRestoreKey);
      return value == 'true';
    } catch (e) {
      print('❌ Error checking restore status: $e');
      return false;
    }
  }

  /// Clear restore flag
  static Future<void> clearRestoreFlag() async {
    try {
      await _storage.write(key: _needsRestoreKey, value: 'false');
    } catch (e) {
      print('❌ Error clearing restore flag: $e');
    }
  }

  static String _formatTimestamp(int timestamp) {
    if (timestamp == 0) return 'Never';
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}';
  }
}
