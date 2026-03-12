import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:vantaiso/core/utils/navigation_service.dart';
import 'package:vantaiso/features/notifications/data/services/notification_cache_service.dart';

/// Callback type for when FCM token is refreshed
typedef OnTokenRefreshCallback = void Function(String newToken);

/// Service to handle Firebase Cloud Messaging (FCM) for push notifications
class FirebaseMessagingService {
  static final FirebaseMessagingService _instance =
      FirebaseMessagingService._internal();
  factory FirebaseMessagingService() => _instance;
  FirebaseMessagingService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  /// Callback to notify when token is refreshed (should be set by auth layer)
  OnTokenRefreshCallback? _onTokenRefresh;

  /// Set callback for token refresh events
  void setOnTokenRefreshCallback(OnTokenRefreshCallback? callback) {
    _onTokenRefresh = callback;
  }

  /// Initialize Firebase Messaging
  Future<void> initialize() async {
    print('🔥 ===== INITIALIZING FIREBASE MESSAGING =====');

    // Request notification permissions
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    print('🔐 Permission status: ${settings.authorizationStatus}');
    print('🔐 Alert: ${settings.alert}');
    print('🔐 Badge: ${settings.badge}');
    print('🔐 Sound: ${settings.sound}');

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('✅ User granted notification permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      print('⚠️  User granted provisional notification permission');
    } else {
      print('❌ User declined notification permission');
      print('❌ Cannot receive push notifications without permission');
      return;
    }

    // Get FCM token
    print('📱 Requesting FCM token...');
    _fcmToken = await _firebaseMessaging.getToken();
    if (_fcmToken != null) {
      print('✅ FCM Token obtained successfully');
      print('📱 Token length: ${_fcmToken!.length} characters');
      print(
        '📱 First 50 chars: ${_fcmToken!.substring(0, _fcmToken!.length > 50 ? 50 : _fcmToken!.length)}...',
      );
      print('📱 Full FCM Token: $_fcmToken');
    } else {
      print('❌ Failed to get FCM token - token is null');
    }

    // Listen for token refresh
    print('🔄 Setting up token refresh listener...');
    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      print('🔄 ===== FCM TOKEN REFRESHED =====');
      print('🔄 New token length: ${newToken.length}');
      print(
        '🔄 First 50 chars: ${newToken.substring(0, newToken.length > 50 ? 50 : newToken.length)}...',
      );
      print('🔄 ================================');
      _fcmToken = newToken;
      // Notify that token was refreshed - caller should send to backend
      if (_onTokenRefresh != null) {
        print('🔄 Calling onTokenRefresh callback...');
        _onTokenRefresh?.call(newToken);
      } else {
        print('⚠️  No onTokenRefresh callback registered');
      }
    });

    // Configure foreground notification presentation
    print('📲 Configuring foreground notification options...');
    await _firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    print('✅ Foreground notification options set');

    // Initialize local notifications for displaying FCM messages
    await _initializeLocalNotifications();

    // Handle messages when app is in foreground
    print('📨 Setting up foreground message listener...');
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    print('✅ Foreground message listener registered');

    // Handle notification taps when app is in background/terminated
    print('👆 Setting up background/terminated tap listener...');
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);
    print('✅ Background/terminated tap listener registered');

    // Check if app was opened from a terminated state via notification
    print(
      '🔍 Checking for initial message (app opened from terminated state)...',
    );
    RemoteMessage? initialMessage = await _firebaseMessaging
        .getInitialMessage();
    if (initialMessage != null) {
      print('📬 Initial message found! App was opened from notification');
      print('📬 Message data: ${initialMessage.data}');
      _handleNotificationTap(initialMessage);
    } else {
      print('📭 No initial message (normal app start)');
    }

    print('✅ ===== FIREBASE MESSAGING INITIALIZED SUCCESSFULLY =====');
  }

  /// Initialize local notifications for displaying FCM messages
  Future<void> _initializeLocalNotifications() async {
    print('📲 ===== INITIALIZING LOCAL NOTIFICATIONS =====');

    const androidSettings = AndroidInitializationSettings('ic_notification');
    const iosSettings = DarwinInitializationSettings();

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    print('📲 Calling local notifications initialize...');
    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        print('👆 ===== LOCAL NOTIFICATION RESPONSE =====');
        print('👆 Notification ID: ${details.id}');
        print('👆 Action ID: ${details.actionId}');
        print('👆 Input: ${details.input}');
        print('👆 Payload: ${details.payload}');
        print('👆 =======================================');
        if (details.payload != null) {
          _handleLocalNotificationTap(details.payload!);
        } else {
          print('⚠️  No payload in notification response');
        }
      },
    );
    print('✅ Local notifications initialized');

    // Create Android notification channel
    print('📲 Creating Android notification channel...');
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      showBadge: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    print('✅ Android notification channel created: ${channel.id}');
    print('✅ ===== LOCAL NOTIFICATIONS READY =====');
  }

  /// Handle FCM message when app is in foreground
  void _handleForegroundMessage(RemoteMessage message) async {
    print('📨 ===== FOREGROUND MESSAGE RECEIVED =====');
    print('📨 Message ID: ${message.messageId}');
    print('📨 Sent Time: ${message.sentTime}');
    print('📨 Title: ${message.notification?.title}');
    print('📨 Body: ${message.notification?.body}');
    print('📨 Data: ${message.data}');
    print('📨 Data Type: ${message.data['type']}');
    print('📨 Data planId: ${message.data['planId']}');
    print('📨 Data vehicleId: ${message.data['vehicleId']}');
    print('📨 ========================================');

    // Cache notification for 7 days
    await NotificationCacheService.cacheNotification(
      id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: message.notification?.title ?? 'Thông báo',
      body: message.notification?.body ?? '',
      type: message.data['type'] ?? 'UNKNOWN',
      data: message.data,
    );

    // Display notification using local notifications
    _showLocalNotification(message);
  }

  /// Show local notification from FCM message
  Future<void> _showLocalNotification(RemoteMessage message) async {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    print('🔔 ===== SHOWING LOCAL NOTIFICATION =====');
    print('🔔 Has notification object: ${notification != null}');
    print('🔔 Message data: ${message.data}');

    if (notification != null) {
      print('🔔 Title: ${notification.title}');
      print('🔔 Body: ${notification.body}');
      print('🔔 Android icon: ${android?.smallIcon}');

      await _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel',
            'High Importance Notifications',
            channelDescription:
                'This channel is used for important notifications.',
            importance: Importance.max,
            priority: Priority.high,
            icon: android?.smallIcon ?? 'ic_notification',
            playSound: true,
            enableVibration: true,
            styleInformation: BigTextStyleInformation(
              notification.body ?? '',
              contentTitle: notification.title,
            ),
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: _encodePayload(message.data),
      );

      print('✅ Notification displayed');
    } else {
      print('⚠️  No notification content in message');
    }
  }

  /// Handle notification tap (background/terminated state)
  void _handleNotificationTap(RemoteMessage message) {
    print('👆 ===== NOTIFICATION TAPPED (FCM) =====');
    print('👆 Message ID: ${message.messageId}');
    print('👆 Data: ${message.data}');
    print('👆 =======================================');
    _navigateBasedOnPayload(message.data);
  }

  /// Handle local notification tap
  void _handleLocalNotificationTap(String payload) {
    print('👆 ===== LOCAL NOTIFICATION TAPPED =====');
    print('👆 Payload: $payload');
    print('👆 ========================================');
    final data = _decodePayload(payload);
    print('👆 Decoded data: $data');
    _navigateBasedOnPayload(data);
  }

  /// Navigate to appropriate screen based on notification payload
  void _navigateBasedOnPayload(Map<String, dynamic> data) {
    print('🧭 ===== NAVIGATING BASED ON PAYLOAD =====');
    print('🧭 Full data: $data');

    final type = data['type'] as String?;
    final vehicleId = data['vehicleId'] as String?;
    final planId = data['planId'] as String?;

    print('🧭 Type: $type');
    print('🧭 Vehicle ID: $vehicleId');
    print('🧭 Plan ID: $planId');

    switch (type) {
      case 'REGISTRATION_EXPIRY':
        print('🧭 Case: REGISTRATION_EXPIRY');
        if (vehicleId != null) {
          print('🧭 Navigating to: /vehicles/$vehicleId');
          NavigationService.navigateTo('/vehicles/$vehicleId');
        } else {
          print('⚠️  No vehicleId provided');
        }
        break;
      case 'PLAN_ACCEPTED':
        print('🧭 Case: PLAN_ACCEPTED');
        if (planId != null) {
          print('🧭 Navigating to: /plans/$planId');
          NavigationService.navigateTo('/plans/$planId');
        } else {
          print('⚠️  No planId provided');
        }
        break;
      case 'PLAN_REJECTED':
        print('🧭 Case: PLAN_REJECTED');
        if (planId != null) {
          print('🧭 Navigating to: /plans/$planId');
          NavigationService.navigateTo('/plans/$planId');
        } else {
          print('⚠️  No planId provided');
        }
        break;
      case 'PREMIUM_ACTIVATED':
        print('🧭 Case: PREMIUM_ACTIVATED');
        print('🧭 Navigating to: /notifications');
        NavigationService.navigateTo('/notifications');
        break;
      default:
        print('🧭 Case: DEFAULT (unknown type: $type)');
        print('🧭 Navigating to: /notifications');
        NavigationService.navigateTo('/notifications');
    }
    print('🧭 ========================================');
  }

  /// Encode payload to string
  String _encodePayload(Map<String, dynamic> data) {
    return data.entries.map((e) => '${e.key}=${e.value}').join('&');
  }

  /// Decode payload from string
  Map<String, dynamic> _decodePayload(String payload) {
    final map = <String, dynamic>{};
    for (final pair in payload.split('&')) {
      final parts = pair.split('=');
      if (parts.length == 2) {
        map[parts[0]] = parts[1];
      }
    }
    return map;
  }

  /// Get current FCM token (request new one if needed)
  Future<String?> getToken() async {
    if (_fcmToken != null) {
      print('📱 Using cached FCM token');
      return _fcmToken;
    }
    print('📱 Requesting new FCM token...');
    _fcmToken = await _firebaseMessaging.getToken();
    print('📱 Got FCM token: ${_fcmToken?.substring(0, 30)}...');
    return _fcmToken;
  }

  /// Delete FCM token (e.g., on logout)
  Future<void> deleteToken() async {
    await _firebaseMessaging.deleteToken();
    _fcmToken = null;
    print('🗑️  FCM token deleted');
  }
}

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('📨 Background message: ${message.notification?.title}');
  // Handle background message here if needed
}
