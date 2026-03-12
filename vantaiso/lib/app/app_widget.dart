import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vantaiso/app/router/app_router.dart';
import 'package:vantaiso/core/localization/l10n.dart';
import 'package:vantaiso/core/localization/locale_provider.dart';
import 'package:vantaiso/core/theme/theme_provider.dart';
import 'package:vantaiso/core/theme/theme_persistence.dart';
import 'package:vantaiso/core/widgets/token_expiry_manager.dart';
import 'package:vantaiso/core/widgets/notification_restore_wrapper.dart';

class AppWidget extends ConsumerWidget {
  const AppWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(localProvider);
    final themeMode = ref.watch(persistentThemeProvider);

    return NotificationRestoreWrapper(
      child: TokenExpiryManager(
        child: MaterialApp.router(
          routerConfig: router,
          debugShowCheckedModeBanner: false,
          locale: locale,
          theme: buildLightTheme(context),
          darkTheme: buildDarkTheme(context),
          themeMode: themeMode,
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          // Error builder to prevent white screen crashes in release mode
          builder: (context, child) {
            // Prevent overflow errors by wrapping with error boundary
            ErrorWidget.builder = (FlutterErrorDetails details) {
              return Material(
                child: Container(
                  color: Colors.white,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 60,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Đã xảy ra lỗi',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Vui lòng thử lại',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            };

            return child ?? const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

extension on LocalizationsDelegate<S> {
  Iterable<Locale> get supportedLocales => const [
    Locale('en', 'US'),
    Locale('vi', 'VN'),
  ];
}
