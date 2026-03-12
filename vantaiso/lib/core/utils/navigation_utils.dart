import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Navigation utility class for smooth and centralized routing
///
/// This utility provides smooth navigation transitions and centralized route management
/// for the entire application. It ensures consistent navigation behavior and makes it
/// easy to update navigation logic across the app.
///
/// Usage examples:
/// ```dart
/// // Basic navigation
/// NavigationUtils.goToLogin(context);
/// NavigationUtils.goToHome(context);
///
/// // Using extension methods
/// context.goToLogin();
/// context.goToHome();
///
/// // Custom transitions
/// NavigationUtils.navigateWithCustomTransition(
///   context: context,
///   page: MyPage(),
///   transitionType: TransitionType.slideFromBottom,
/// );
///
/// // Smooth dialogs
/// NavigationUtils.showSmoothDialog(
///   context: context,
///   dialog: AlertDialog(...),
/// );
/// ```
class NavigationUtils {
  // Private constructor to prevent instantiation
  NavigationUtils._();

  // Route paths constants
  static const String loginRoute = '/auth/login';
  static const String registerRoute = '/auth/register';
  static const String forgotPasswordRoute = '/auth/forgot-password';
  static const String verifyOtpRoute = '/auth/verify-otp';
  static const String homeRoute = '/home';
  static const String rootRoute = '/';

  /// Navigate to login page
  static void goToLogin(BuildContext context) {
    if (!context.mounted) return;
    context.go(loginRoute);
  }

  /// Navigate to register page
  static void goToRegister(BuildContext context) {
    if (!context.mounted) return;
    context.go(registerRoute);
  }

  /// Navigate to forgot password page
  static void goToForgotPassword(BuildContext context) {
    if (!context.mounted) return;
    context.go(forgotPasswordRoute);
  }

  /// Navigate to verify OTP page with email parameter
  static void goToVerifyOtp(
    BuildContext context,
    String email, {
    bool autoSendOtp = false,
  }) {
    if (!context.mounted) return;
    final uri = Uri(
      path: verifyOtpRoute,
      queryParameters: {'email': email, if (autoSendOtp) 'autoSendOtp': 'true'},
    );
    context.go(uri.toString());
  }

  /// Navigate to verify OTP page with auto-send OTP (for account activation)
  static void goToVerifyOtpWithAutoSend(BuildContext context, String email) {
    goToVerifyOtp(context, email, autoSendOtp: true);
  }

  /// Navigate to home page
  static void goToHome(BuildContext context) {
    if (!context.mounted) return;
    context.go(homeRoute);
  }

  /// Navigate back to previous screen
  static void pop(BuildContext context) {
    if (!context.mounted) return;
    Navigator.of(context).pop();
  }

  /// Generic navigation to any route
  static void push(BuildContext context, String route) {
    if (!context.mounted) return;
    context.push(route);
  }

  /// Replace current route with new route
  static void replace(BuildContext context, String route) {
    if (!context.mounted) return;
    context.pushReplacement(route);
  }

  /// Push new route and remove all previous routes (clear stack)
  static void goAndClearStack(BuildContext context, String route) {
    if (!context.mounted) return;
    context.go(route);
  }

  /// Custom smooth page transition
  static PageRouteBuilder<T> createSmoothTransition<T extends Object?>({
    required Widget page,
    RouteSettings? settings,
    Duration duration = const Duration(milliseconds: 300),
    TransitionType transitionType = TransitionType.slideFromRight,
  }) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return _buildTransition(
          animation,
          secondaryAnimation,
          child,
          transitionType,
        );
      },
    );
  }

  /// Build transition based on type
  static Widget _buildTransition(
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
    TransitionType type,
  ) {
    switch (type) {
      case TransitionType.slideFromRight:
        return SlideTransition(
          position:
              Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeInOut),
              ),
          child: child,
        );

      case TransitionType.slideFromLeft:
        return SlideTransition(
          position:
              Tween<Offset>(
                begin: const Offset(-1.0, 0.0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeInOut),
              ),
          child: child,
        );

      case TransitionType.slideFromBottom:
        return SlideTransition(
          position:
              Tween<Offset>(
                begin: const Offset(0.0, 1.0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeInOut),
              ),
          child: child,
        );

      case TransitionType.fadeIn:
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: child,
        );

      case TransitionType.scaleIn:
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: child,
        );

      case TransitionType.slideAndFade:
        return SlideTransition(
          position:
              Tween<Offset>(
                begin: const Offset(0.3, 0.0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeInOut),
              ),
          child: FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            ),
            child: child,
          ),
        );
    }
  }

  /// Show smooth dialog with custom transition
  static Future<T?> showSmoothDialog<T>({
    required BuildContext context,
    required Widget dialog,
    bool barrierDismissible = true,
    Color? barrierColor,
    String? barrierLabel,
  }) {
    if (!context.mounted) return Future.value(null);

    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: barrierColor ?? Colors.black54,
      barrierLabel:
          barrierLabel ?? (barrierDismissible ? 'Dismiss dialog' : null),
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) => dialog,
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            ),
            child: child,
          ),
        );
      },
    );
  }

  /// Show smooth bottom sheet
  static Future<T?> showSmoothBottomSheet<T>({
    required BuildContext context,
    required Widget child,
    bool isScrollControlled = false,
    bool enableDrag = true,
    bool showDragHandle = false,
    Color? backgroundColor,
    double? elevation,
    ShapeBorder? shape,
  }) {
    if (!context.mounted) return Future.value(null);

    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      enableDrag: enableDrag,
      showDragHandle: showDragHandle,
      backgroundColor: backgroundColor,
      elevation: elevation,
      shape: shape,
      transitionAnimationController: AnimationController(
        vsync: Navigator.of(context),
        duration: const Duration(milliseconds: 300),
      ),
      builder: (context) => child,
    );
  }

  /// Navigate with custom animation using Navigator
  static Future<T?> navigateWithCustomTransition<T extends Object?>({
    required BuildContext context,
    required Widget page,
    TransitionType transitionType = TransitionType.slideFromRight,
    Duration duration = const Duration(milliseconds: 300),
    bool replace = false,
  }) {
    if (!context.mounted) return Future.value(null);

    final route = createSmoothTransition<T>(
      page: page,
      duration: duration,
      transitionType: transitionType,
    );

    if (replace) {
      return Navigator.of(context).pushReplacement(route);
    } else {
      return Navigator.of(context).push(route);
    }
  }

  /// Safe navigation wrapper that checks if context is mounted
  static void safeNavigate(BuildContext context, VoidCallback navigation) {
    if (context.mounted) {
      navigation();
    }
  }

  /// Get current route name
  static String? getCurrentRoute(BuildContext context) {
    return GoRouterState.of(context).matchedLocation;
  }

  /// Check if current route matches given route
  static bool isCurrentRoute(BuildContext context, String route) {
    return getCurrentRoute(context) == route;
  }
}

/// Enum for different transition types
enum TransitionType {
  slideFromRight,
  slideFromLeft,
  slideFromBottom,
  fadeIn,
  scaleIn,
  slideAndFade,
}

/// Extension on BuildContext for easier navigation
extension NavigationExtension on BuildContext {
  /// Navigate to login
  void goToLogin() => NavigationUtils.goToLogin(this);

  /// Navigate to register
  void goToRegister() => NavigationUtils.goToRegister(this);

  /// Navigate to forgot password
  void goToForgotPassword() => NavigationUtils.goToForgotPassword(this);

  /// Navigate to verify OTP
  void goToVerifyOtp(String email, {bool autoSendOtp = false}) =>
      NavigationUtils.goToVerifyOtp(this, email, autoSendOtp: autoSendOtp);

  /// Navigate to verify OTP with auto-send
  void goToVerifyOtpWithAutoSend(String email) =>
      NavigationUtils.goToVerifyOtpWithAutoSend(this, email);

  /// Navigate to home
  void goToHome() => NavigationUtils.goToHome(this);

  /// Navigate back safely
  void goBackSafe() => NavigationUtils.pop(this);

  /// Pop safely
  void popSafe() => NavigationUtils.pop(this);

  /// Get current route
  String? get currentRoute => NavigationUtils.getCurrentRoute(this);

  /// Check if current route matches
  bool isRoute(String route) => NavigationUtils.isCurrentRoute(this, route);

  /// Safe navigation
  void safeNavigate(VoidCallback navigation) =>
      NavigationUtils.safeNavigate(this, navigation);
}
