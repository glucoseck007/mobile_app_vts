import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

/// Service to track shown notifications and enforce once-per-day limit
class NotificationTrackingService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _shownNotificationsKey = 'shown_notifications_today';
  static const String _lastResetDateKey = 'last_reset_date';

  /// Check if a notification has been shown today
  static Future<bool> hasBeenShownToday(String notificationKey) async {
    await _resetIfNewDay();

    final shownData = await _storage.read(key: _shownNotificationsKey);
    if (shownData == null || shownData.isEmpty) {
      return false;
    }

    try {
      final shownList = List<String>.from(jsonDecode(shownData));
      return shownList.contains(notificationKey);
    } catch (e) {
      print('Error checking shown notifications: $e');
      return false;
    }
  }

  /// Mark a notification as shown today
  static Future<void> markAsShownToday(String notificationKey) async {
    await _resetIfNewDay();

    final shownData = await _storage.read(key: _shownNotificationsKey);
    List<String> shownList = [];

    if (shownData != null && shownData.isNotEmpty) {
      try {
        shownList = List<String>.from(jsonDecode(shownData));
      } catch (e) {
        print('Error reading shown notifications: $e');
      }
    }

    if (!shownList.contains(notificationKey)) {
      shownList.add(notificationKey);
      await _storage.write(
        key: _shownNotificationsKey,
        value: jsonEncode(shownList),
      );
      print('✅ Marked notification as shown: $notificationKey');
    }
  }

  /// Reset the list if it's a new day
  static Future<void> _resetIfNewDay() async {
    final lastResetStr = await _storage.read(key: _lastResetDateKey);
    final today = DateTime.now().toIso8601String().substring(
      0,
      10,
    ); // YYYY-MM-DD

    if (lastResetStr == null || lastResetStr != today) {
      // It's a new day, reset the list
      await _storage.delete(key: _shownNotificationsKey);
      await _storage.write(key: _lastResetDateKey, value: today);
      print('🔄 Reset notification tracking for new day: $today');
    }
  }

  /// Get list of notifications shown today (for debugging)
  static Future<List<String>> getShownToday() async {
    await _resetIfNewDay();

    final shownData = await _storage.read(key: _shownNotificationsKey);
    if (shownData == null || shownData.isEmpty) {
      return [];
    }

    try {
      return List<String>.from(jsonDecode(shownData));
    } catch (e) {
      print('Error getting shown notifications: $e');
      return [];
    }
  }

  /// Clear all tracking data (for testing)
  static Future<void> clearAll() async {
    await _storage.delete(key: _shownNotificationsKey);
    await _storage.delete(key: _lastResetDateKey);
    print('🗑️ Cleared all notification tracking data');
  }
}
