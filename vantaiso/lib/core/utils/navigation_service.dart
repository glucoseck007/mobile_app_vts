import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Global navigation service for handling navigation from background tasks
/// and notification callbacks where BuildContext is not available
class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// Navigate to vehicles list page
  static Future<void> navigateToVehiclesPage() async {
    final context = navigatorKey.currentContext;
    if (context != null && context.mounted) {
      // Use GoRouter to navigate to vehicles page
      context.go('/vehicles');
    } else {
      print('⚠️ Navigation context not available');
    }
  }

  /// Navigate to any route
  static Future<void> navigateTo(String route) async {
    final context = navigatorKey.currentContext;
    if (context != null && context.mounted) {
      // Use go() instead of push() to replace navigation stack
      // This prevents duplicate routes when navigating from notifications
      context.go(route);
    } else {
      print('⚠️ Navigation context not available');
    }
  }

  /// Get current context
  static BuildContext? get context => navigatorKey.currentContext;
}
