import 'dart:async';
import 'dart:developer' as dev;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vantaiso/core/session/session_provider.dart';

class AppConfig {
  final String flavor;
  final String apiBaseUrl;
  final bool enableHttpLogging;
  final bool allowBadCertificates;

  const AppConfig({
    required this.flavor,
    required this.apiBaseUrl,
    this.enableHttpLogging = false,
    this.allowBadCertificates = false,
  });

  /// Build from `--dart-define` arguments
  factory AppConfig.fromEnv() {
    return const AppConfig(
      flavor: String.fromEnvironment('FLAVOR', defaultValue: 'development'),
      apiBaseUrl: String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'https://vantaiso247.com/dangkiem/api',
      ),
      enableHttpLogging:
          String.fromEnvironment(
            'ENABLE_HTTP_LOGGING',
            defaultValue: 'false',
          ) ==
          'true',
      allowBadCertificates:
          String.fromEnvironment(
            'ALLOW_BAD_CERTIFICATES',
            defaultValue: 'false',
          ) ==
          'true',
    );
  }

  AppConfig copyWith({
    String? flavor,
    String? apiBaseUrl,
    bool? enableHttpLogging,
    bool? allowBadCertificates,
  }) {
    return AppConfig(
      flavor: flavor ?? this.flavor,
      apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
      enableHttpLogging: enableHttpLogging ?? this.enableHttpLogging,
      allowBadCertificates: allowBadCertificates ?? this.allowBadCertificates,
    );
  }
}

///Global provider for reading config anywhere
final configProvider = Provider<AppConfig>((ref) => AppConfig.fromEnv());

class LoggerObserver extends ProviderObserver {
  @override
  void didUpdateProvider(
    ProviderBase provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    dev.log('''
      {
        "provider": "${provider.name ?? provider.runtimeType}",
        "oldValue": "$previousValue",
        "newValue": "$newValue"
      }
      ''', name: 'Riverpod');
  }

  void handleUncaughtError(
    ProviderBase provider,
    Object error,
    StackTrace stackTrace,
    ProviderContainer container,
  ) {
    dev.log(
      'Uncaught error in provider ${provider.name ?? provider.runtimeType}',
      name: 'Riverpod',
      error: error,
      stackTrace: stackTrace,
    );
  }
}

class AppBootstrap {
  static Future<void> run({
    required Widget app,
    AppConfig? config,
    List<ProviderObserver>? observers,
    Future<void> Function(ProviderContainer container)? onReady,
  }) async {
    WidgetsFlutterBinding.ensureInitialized();

    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Tidy status/navigation bars at boot (theme will style them later anyway).
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    // Route all Flutter framework errors into the current zone.
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      Zone.current.handleUncaughtError(
        details.exception,
        details.stack ?? StackTrace.empty,
      );
    };

    // Catch uncaught async errors (outside FlutterError).
    runZonedGuarded(
      () async {
        // Build a shared container so you can do pre-run work with providers.
        final container = ProviderContainer(
          overrides: [
            if (config != null) configProvider.overrideWithValue(config),
          ],
          observers: observers ?? [LoggerObserver()],
        );

        //hydrate session before UI mounts
        await container.read(sessionProvider.notifier).hydrate();

        // Mount the app using the same container.
        runApp(UncontrolledProviderScope(container: container, child: app));
      },
      (Object error, StackTrace stack) {
        dev.log(
          'Uncaught top-level error: $error',
          name: 'bootstrap',
          error: error,
          stackTrace: stack,
        );
      },
    );
  }
}

