import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import 'package:vantaiso/core/utils/app_logger.dart';
import 'package:vantaiso/core/utils/navigation_service.dart';
import 'package:vantaiso/features/notifications/data/services/notification_tracking_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _notificationsKey = 'scheduled_notifications';
  static const String _preferencesKey = 'notification_preferences';

  late FlutterLocalNotificationsPlugin _localNotifications;

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Ensure timezone is initialized (safety check)
      try {
        tz.local;
      } catch (e) {
        tz_data.initializeTimeZones();
        tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));
      }

      // Initialize local notifications
      _localNotifications = FlutterLocalNotificationsPlugin();

      const androidSettings = AndroidInitializationSettings('ic_notification');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Request notification permissions (non-blocking for already granted)
      _requestPermissions().catchError((e) {
        AppLogger.w('Permission request error (non-critical): $e');
      });

      _isInitialized = true;
    } catch (e) {
      AppLogger.e('Notification service initialization failed', e);
      rethrow;
    }
  }

  Future<void> _requestPermissions() async {
    AppLogger.d('Requesting permissions...');

    // Request Android notification permissions (run in parallel)
    final androidImpl = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidImpl != null) {
      // Run permission requests in parallel to reduce delay
      final results = await Future.wait([
        androidImpl.requestNotificationsPermission(),
        androidImpl.requestExactAlarmsPermission(),
      ]);

      final notificationGranted = results[0];
      final alarmGranted = results[1];

      AppLogger.d('Notification: $notificationGranted | Alarms: $alarmGranted');

      if (alarmGranted == false) {
        AppLogger.w('Enable "Alarms & reminders" in Settings');
      }
    }

    // Request iOS permissions
    final iosImpl = _localNotifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();

    if (iosImpl != null) {
      await iosImpl.requestPermissions(alert: true, badge: true, sound: true);
    }

    AppLogger.d('Permissions requested');
  }

  Future<void> scheduleNotification({
    required String id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    Map<String, dynamic>? payload,
  }) async {
    AppLogger.d(
      'Schedule: $title (${scheduledDate.toString().substring(0, 16)})',
    );

    // Check if notifications are enabled before scheduling
    if (!await areNotificationsEnabled()) {
      AppLogger.d('Notifications disabled — skipping schedule');
      return;
    }

    if (!_isInitialized) {
      await initialize();
    }

    // Convert to timezone aware datetime
    final tzScheduledDate = tz.TZDateTime.from(scheduledDate, tz.local);
    final tzNow = tz.TZDateTime.now(tz.local);

    final secondsUntilNotification = tzScheduledDate
        .difference(tzNow)
        .inSeconds;
    AppLogger.d('In $secondsUntilNotification seconds');

    // Only schedule if the date is in the future
    if (tzScheduledDate.isBefore(tzNow)) {
      AppLogger.d('Cannot schedule in the past');
      return;
    }

    // For very short delays (test mode), use Future.delayed instead
    if (secondsUntilNotification <= 30) {
      AppLogger.d(
        'Test mode detected — using Future.delayed for immediate scheduling',
      );

      // Clear old test notifications before scheduling new one
      await _clearOldTestNotifications();

      _scheduleTestNotification(
        id: id,
        title: title,
        body: body,
        delay: Duration(seconds: secondsUntilNotification),
        payload: payload,
      );
      // Still store it for tracking
      await _storeScheduledNotification(
        id,
        title,
        body,
        scheduledDate,
        payload,
      );
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      'vehicle_reminders',
      'Vehicle Reminders',
      channelDescription:
          'Notifications for vehicle inspections, insurance, and license reminders',
      importance: Importance.max,
      priority: Priority.high,
      icon: 'ic_notification',
      largeIcon: DrawableResourceAndroidBitmap('ic_launcher_foreground'),
      enableVibration: true,
      playSound: true,
      channelShowBadge: true,
      visibility: NotificationVisibility.public,
      category: AndroidNotificationCategory.alarm,
      autoCancel: true,
      ongoing: false,
      ticker: 'Nhắc nhở phương tiện',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      // Schedule với Android native scheduler
      await _localNotifications.zonedSchedule(
        id.hashCode,
        title,
        body,
        tzScheduledDate,
        notificationDetails,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload != null ? jsonEncode(payload) : null,
      );

      AppLogger.d('Scheduled #${id.hashCode}');
      AppLogger.d('Will trigger at: ${scheduledDate.toString()}');
      AppLogger.d(
        'Time until notification: ${(secondsUntilNotification / 86400).toStringAsFixed(1)} days',
      );

      // Store notification info locally for tracking
      await _storeScheduledNotification(
        id,
        title,
        body,
        scheduledDate,
        payload,
      );

      // Verify notification was scheduled
      await _verifyScheduledNotification(id.hashCode);
    } catch (e) {
      AppLogger.e('Schedule error — ID: $id, date: $scheduledDate', e);
      rethrow;
    }
  }

  /// Schedule test notification with Future.delayed
  void _scheduleTestNotification({
    required String id,
    required String title,
    required String body,
    required Duration delay,
    Map<String, dynamic>? payload,
  }) {
    AppLogger.d('Test notification will show in ${delay.inSeconds} seconds');
    Future.delayed(delay, () async {
      AppLogger.d('Showing test notification now!');
      await _showTestNotification(
        id: id,
        title: title,
        body: body,
        payload: payload,
      );
    });
  }

  /// Clear old test notifications from pending queue
  Future<void> _clearOldTestNotifications() async {
    try {
      final pending = await _localNotifications.pendingNotificationRequests();
      int cleared = 0;

      for (final notification in pending) {
        // Check if this is a test notification by checking the title
        if (notification.title?.contains('TEST SCHEDULE') == true) {
          await _localNotifications.cancel(notification.id);
          cleared++;
        }
      }

      if (cleared > 0) {
        AppLogger.d('Cleared $cleared old test notification(s)');
      }
    } catch (e) {
      AppLogger.w('Could not clear old test notifications: $e');
    }
  }

  Future<void> _verifyScheduledNotification(int hashCode) async {
    try {
      final pending = await _localNotifications.pendingNotificationRequests();
      final found = pending.any((n) => n.id == hashCode);

      if (found) {
        AppLogger.d('Verified: Notification is in pending queue');
      } else {
        AppLogger.w('Warning: Notification not found in pending queue');
      }
    } catch (e) {
      AppLogger.w('Could not verify notification: $e');
    }
  }

  Future<void> cancelNotification(String id) async {
    if (!_isInitialized) await initialize();
    await _localNotifications.cancel(id.hashCode);
    await _removeStoredNotification(id);
  }

  Future<void> cancelAllNotifications() async {
    if (!_isInitialized) await initialize();
    await _localNotifications.cancelAll();
    await _storage.delete(key: _notificationsKey);
  }

  Future<List<Map<String, dynamic>>> getScheduledNotifications() async {
    final storedData = await _storage.read(key: _notificationsKey);
    if (storedData == null) return [];

    final notifications = List<Map<String, dynamic>>.from(
      jsonDecode(storedData),
    );

    // Filter out past notifications
    final now = DateTime.now();
    final activeNotifications = notifications.where((notification) {
      final scheduledDate = DateTime.parse(notification['scheduledDate']);
      return scheduledDate.isAfter(now);
    }).toList();

    // Update storage with active notifications only
    if (activeNotifications.length != notifications.length) {
      await _storage.write(
        key: _notificationsKey,
        value: jsonEncode(activeNotifications),
      );
    }

    return activeNotifications;
  }

  Future<void> _storeScheduledNotification(
    String id,
    String title,
    String body,
    DateTime scheduledDate,
    Map<String, dynamic>? payload,
  ) async {
    final notifications = await getScheduledNotifications();

    // Remove existing notification with same ID
    final existingCount = notifications.length;
    notifications.removeWhere((n) => n['id'] == id);
    if (notifications.length < existingCount) {
      AppLogger.d('Replaced existing notification with ID: $id');
    }

    // Add new notification
    notifications.add({
      'id': id,
      'title': title,
      'body': body,
      'scheduledDate': scheduledDate.toIso8601String(),
      'payload': payload,
      'createdAt': DateTime.now().toIso8601String(),
    });

    await _storage.write(
      key: _notificationsKey,
      value: jsonEncode(notifications),
    );

    AppLogger.d(
      'Stored notification metadata (Total: ${notifications.length})',
    );
  }

  Future<void> _removeStoredNotification(String id) async {
    final notifications = await getScheduledNotifications();
    notifications.removeWhere((n) => n['id'] == id);

    await _storage.write(
      key: _notificationsKey,
      value: jsonEncode(notifications),
    );
  }

  Future<void> saveNotificationPreferences({
    required bool enableVehicleInspection,
    required bool enableInsuranceExpiry,
    required bool enableLicenseExpiry,
    required List<int> vehicleInspectionDays,
    required List<int> insuranceDays,
    required List<int> licenseDays,
  }) async {
    final preferences = {
      'enableVehicleInspection': enableVehicleInspection,
      'enableInsuranceExpiry': enableInsuranceExpiry,
      'enableLicenseExpiry': enableLicenseExpiry,
      'vehicleInspectionDays': vehicleInspectionDays,
      'insuranceDays': insuranceDays,
      'licenseDays': licenseDays,
      'updatedAt': DateTime.now().toIso8601String(),
    };

    await _storage.write(key: _preferencesKey, value: jsonEncode(preferences));
  }

  Future<Map<String, dynamic>> getNotificationPreferences() async {
    final storedData = await _storage.read(key: _preferencesKey);
    if (storedData == null) {
      // Return default preferences
      return {
        'enableVehicleInspection': true,
        'enableInsuranceExpiry': true,
        'enableLicenseExpiry': true,
        'vehicleInspectionDays': [7, 14],
        'insuranceDays': [7, 14],
        'licenseDays': [30, 60],
      };
    }

    return Map<String, dynamic>.from(jsonDecode(storedData));
  }

  // Check if any notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    final prefs = await getNotificationPreferences();
    return prefs['enableVehicleInspection'] == true ||
        prefs['enableInsuranceExpiry'] == true ||
        prefs['enableLicenseExpiry'] == true;
  }

  // Background task for checking and sending notifications
  Future<void> performBackgroundCheck() async {
    // Check if notifications are enabled before processing
    if (!await areNotificationsEnabled()) {
      AppLogger.d('Notifications are disabled, skipping background check');
      return;
    }

    if (!_isInitialized) await initialize();

    final notifications = await getScheduledNotifications();
    final now = DateTime.now();

    for (final notification in notifications) {
      final scheduledDate = DateTime.parse(notification['scheduledDate']);

      // Check if notification should be sent (within 1 hour of scheduled time)
      if (scheduledDate.isBefore(now) &&
          scheduledDate.isAfter(now.subtract(const Duration(hours: 1)))) {
        // Check if already shown today
        final notificationKey = _generateNotificationKey(
          notification['id'],
          notification['payload'] as Map<String, dynamic>?,
        );

        if (await NotificationTrackingService.hasBeenShownToday(
          notificationKey,
        )) {
          AppLogger.d(
            'Notification already shown today, skipping: $notificationKey',
          );
          await _removeStoredNotification(notification['id']);
          continue;
        }

        // Send the notification immediately
        await _localNotifications.show(
          notification['id'].hashCode,
          notification['title'],
          notification['body'],
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'vehicle_reminders',
              'Vehicle Reminders',
              importance: Importance.max,
              priority: Priority.high,
              icon: 'ic_notification',
              largeIcon: DrawableResourceAndroidBitmap(
                'ic_launcher_foreground',
              ),
              enableVibration: true,
              playSound: true,
              channelShowBadge: true,
              visibility: NotificationVisibility.public,
              category: AndroidNotificationCategory.alarm,
              autoCancel: true,
              ticker: 'Nhắc nhở phương tiện',
            ),
          ),
          payload: notification['payload'] != null
              ? jsonEncode(notification['payload'])
              : null,
        );

        // Mark as shown today
        await NotificationTrackingService.markAsShownToday(notificationKey);

        // Mark as sent (remove from storage)
        await _removeStoredNotification(notification['id']);
      }
    }
  }

  void _onNotificationTapped(NotificationResponse response) async {
    AppLogger.d('Notification tapped: ${response.payload}');

    if (response.payload == null || response.payload!.isEmpty) {
      AppLogger.w('No payload in notification');
      return;
    }

    try {
      // Parse the payload
      final payload = jsonDecode(response.payload!);
      final type = payload['type'] as String?;

      // Handle vehicleId - can be String or int
      final vehicleIdRaw = payload['vehicleId'];
      final vehicleId = vehicleIdRaw?.toString();

      AppLogger.d('Type: $type | Vehicle ID: $vehicleId');

      // Navigate based on notification type
      if (type == 'vehicle_inspection' && vehicleId != null) {
        await NavigationService.navigateToVehiclesPage();
      } else if (type == 'insurance_expiry' && vehicleId != null) {
        await NavigationService.navigateToVehiclesPage();
      } else if (type == 'license_expiry') {
        final licenseIdRaw = payload['licenseId'];
        final licenseId = licenseIdRaw?.toString();
        if (licenseId != null) {
          AppLogger.d('Navigate to license page: $licenseId');
          // Navigate to license page (implement as needed)
        }
      } else {
        AppLogger.w(
          'Unknown notification type or missing vehicle ID — type: $type, vehicleId: $vehicleId',
        );
      }
    } catch (e, stackTrace) {
      AppLogger.e('Error parsing notification payload', e, stackTrace);
    }
  }

  /// Get all pending notification requests (for debugging)
  Future<void> logPendingNotifications() async {
    if (!_isInitialized) await initialize();

    try {
      final pending = await _localNotifications.pendingNotificationRequests();
      AppLogger.d('Pending: ${pending.length}');
      for (final n in pending) {
        AppLogger.d('  #${n.id}: ${n.title}');
      }
    } catch (e) {
      AppLogger.e('Error listing pending notifications', e);
    }
  }

  /// Returns the number of pending notifications.
  Future<int> getPendingNotificationCount() async {
    if (!_isInitialized) await initialize();

    try {
      final pending = await _localNotifications.pendingNotificationRequests();
      return pending.length;
    } catch (e) {
      AppLogger.e('Error getting pending count', e);
      return 0;
    }
  }

  /// Show an immediate notification (for testing or instant alerts)
  Future<void> showImmediateNotification({
    required String id,
    required String title,
    required String body,
    Map<String, dynamic>? payload,
  }) async {
    AppLogger.d('Immediate: $title');

    // Check if this notification was already shown today
    final notificationKey = _generateNotificationKey(id, payload);
    if (await NotificationTrackingService.hasBeenShownToday(notificationKey)) {
      AppLogger.d(
        'Notification already shown today, skipping: $notificationKey',
      );
      return;
    }

    if (!_isInitialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'vehicle_reminders',
      'Vehicle Reminders',
      channelDescription:
          'Notifications for vehicle inspections, insurance, and license reminders',
      importance: Importance.max,
      priority: Priority.high,
      icon: 'ic_notification',
      largeIcon: DrawableResourceAndroidBitmap('ic_launcher_foreground'),
      enableVibration: true,
      playSound: true,
      channelShowBadge: true,
      visibility: NotificationVisibility.public,
      category: AndroidNotificationCategory.alarm,
      autoCancel: true,
      ticker: 'Nhắc nhở phương tiện',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      id.hashCode,
      title,
      body,
      notificationDetails,
      payload: payload != null ? jsonEncode(payload) : null,
    );

    // Mark as shown today
    await NotificationTrackingService.markAsShownToday(notificationKey);

    AppLogger.d('Immediate notification shown');
  }

  /// Show a test notification without tracking (always shows)
  Future<void> _showTestNotification({
    required String id,
    required String title,
    required String body,
    Map<String, dynamic>? payload,
  }) async {
    AppLogger.d('Test notification: $title');

    if (!_isInitialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'vehicle_reminders',
      'Vehicle Reminders',
      channelDescription:
          'Notifications for vehicle inspections, insurance, and license reminders',
      importance: Importance.max,
      priority: Priority.high,
      icon: 'ic_notification',
      largeIcon: DrawableResourceAndroidBitmap('ic_launcher_foreground'),
      enableVibration: true,
      playSound: true,
      channelShowBadge: true,
      visibility: NotificationVisibility.public,
      category: AndroidNotificationCategory.alarm,
      autoCancel: true,
      ticker: 'Nhắc nhở phương tiện',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      id.hashCode,
      title,
      body,
      notificationDetails,
      payload: payload != null ? jsonEncode(payload) : null,
    );

    AppLogger.d('Test notification shown');
  }

  /// Generate a unique key for tracking notifications.
  /// For vehicle notifications, use vehicleId + type to ensure one per vehicle per day.
  String _generateNotificationKey(String id, Map<String, dynamic>? payload) {
    if (payload != null) {
      final type = payload['type'];
      final vehicleId = payload['vehicleId'];
      if (type != null && vehicleId != null) {
        return '${type}_$vehicleId';
      }
    }
    return id;
  }
}
