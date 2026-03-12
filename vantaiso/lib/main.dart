import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:vantaiso/app/app_bootstrap.dart';
import 'package:vantaiso/app/app_widget.dart';
import 'package:vantaiso/features/notifications/data/services/notification_service.dart';
import 'package:vantaiso/features/notifications/data/services/notification_cache_service.dart';
import 'package:vantaiso/core/services/firebase_messaging_service.dart';
import 'package:vantaiso/firebase_options.dart';

// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print('📨 ===== BACKGROUND MESSAGE RECEIVED =====');
  print('📨 Message ID: ${message.messageId}');
  print('📨 Sent Time: ${message.sentTime}');
  print('📨 Title: ${message.notification?.title}');
  print('📨 Body: ${message.notification?.body}');
  print('📨 Data: ${message.data}');
  print('📨 Data Type: ${message.data['type']}');
  print('📨 Data planId: ${message.data['planId']}');
  print('📨 Data vehicleId: ${message.data['vehicleId']}');
  print('📨 ==========================================');

  // Cache notification for 7 days
  await NotificationCacheService.cacheNotification(
    id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
    title: message.notification?.title ?? 'Thông báo',
    body: message.notification?.body ?? '',
    type: message.data['type'] ?? 'UNKNOWN',
    data: message.data,
  );
}

Future<void> main() async {
  // CRITICAL: Initialize Flutter binding first
  WidgetsFlutterBinding.ensureInitialized();

  // Enable error reporting in both debug AND release mode to prevent crashes
  // Capture Flutter framework errors
  FlutterError.onError = (FlutterErrorDetails details) {
    if (kDebugMode) {
      print('🔥 FLUTTER ERROR: ${details.exception}');
      print('🔥 STACK TRACE: ${details.stack}');
    }
    // Always present error details gracefully instead of crashing
    FlutterError.presentError(details);
  };

  // Capture async errors - CRITICAL for release builds
  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) {
      print('🔥 ASYNC ERROR: $error');
      print('🔥 ASYNC STACK: $stack');
    }
    // Return true to prevent crash, error is logged
    return true;
  };

  // Initialize Google Mobile Ads SDK
  print('📱 Initializing Google Mobile Ads...');
  await MobileAds.instance.initialize();
  print('✅ Google Mobile Ads initialized');

  // Initialize Firebase
  print('🔥 Initializing Firebase...');
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print('✅ Firebase initialized');

  // Set background message handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // CRITICAL: Initialize Firebase Messaging Service BEFORE app starts
  // to ensure listener is registered early
  print('📱 Pre-initializing Firebase Messaging Service...');
  try {
    await FirebaseMessagingService().initialize();
    print('✅ Firebase Messaging Service pre-initialized');
  } catch (e) {
    print('❌ Failed to pre-initialize Firebase Messaging Service: $e');
  }

  await AppBootstrap.run(
    app: const AppWidget(),
    config: AppConfig.fromEnv(), // Load from --dart-define arguments
    onReady: (container) async {
      try {
        // Initialize timezone data for local notifications first
        print('🌍 Initializing timezones...');
        tz_data.initializeTimeZones();

        // Set the local timezone (Asia/Ho_Chi_Minh for Vietnam)
        // If you want to auto-detect, use: tz.setLocalLocation(tz.getLocation(await FlutterNativeTimezone.getLocalTimezone()));
        final location = tz.getLocation('Asia/Ho_Chi_Minh');
        tz.setLocalLocation(location);
        print('✅ Timezone set to: Asia/Ho_Chi_Minh');

        // Initialize WorkManager for background tasks
        try {
          await Workmanager().initialize(
            callbackDispatcher,
            isInDebugMode: false,
          );

          // Schedule periodic background checks
          await Workmanager().registerPeriodicTask(
            'notificationCheck',
            'notificationCheck',
            frequency: const Duration(hours: 1),
          );
        } catch (e) {
          print('Error during WorkManager initialization: $e');
        }

        // Initialize notification service (but don't re-initialize WorkManager)
        await NotificationService().initialize();

        // Firebase Messaging already initialized before AppBootstrap
        print('ℹ️  Firebase Messaging already initialized');
      } catch (e) {
        print('Error during notification initialization: $e');
        // Continue with app startup even if notifications fail
      }
    },
  );
}

// Background task callback dispatcher
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    switch (task) {
      case 'notificationCheck':
        try {
          await NotificationService().performBackgroundCheck();
        } catch (e) {
          print('Error in background notification check: $e');
        }
        break;
    }
    return Future.value(true);
  });
}
