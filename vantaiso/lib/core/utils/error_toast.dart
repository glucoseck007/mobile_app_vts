import 'package:flutter/material.dart';
import '../error/api_error.dart';
import '../error/error_code_mapper.dart';

class ErrorToast {
  static OverlayEntry? _currentOverlay;

  static void show(BuildContext context, String message, {double? topOffset}) {
    if (!context.mounted) return;

    // Remove any existing toast
    _currentOverlay?.remove();
    _currentOverlay = null;

    // Calculate top position - use custom offset or default
    final double topPosition =
        topOffset ?? (MediaQuery.of(context).padding.top + 36);

    // Create overlay entry for top-positioned toast
    _currentOverlay = OverlayEntry(
      builder: (context) => Positioned(
        top: topPosition,
        left: 16,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.orange.shade400,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );

    // Insert the overlay
    Overlay.of(context).insert(_currentOverlay!);

    // Auto-remove after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      _currentOverlay?.remove();
      _currentOverlay = null;
    });
  }

  static void showLoginError(BuildContext context) {
    show(context, "Đã xảy ra lỗi");
  }

  /// Show error toast for auth pages (register/login) with lower positioning to avoid logo
  static void showAuthError(BuildContext context, String message) {
    // Position the toast lower on auth pages to avoid covering the logo
    // Calculate position based on screen height - around 8% from top
    final screenHeight = MediaQuery.of(context).size.height;
    final topOffset = screenHeight * 0.08;
    show(context, message, topOffset: topOffset);
  }

  /// Show error with specific message handling for ApiError
  static void showApiError(
    BuildContext context,
    ApiError apiError, {
    String? userEmail,
    VoidCallback? onAccountNotActivated,
    double? topOffset,
  }) {
    String? messageToShow;

    apiError.when(
      networkError: (message) => messageToShow = message,
      serverError: (message, statusCode) => messageToShow = message,
      validationError: (message, fieldErrors) => messageToShow = message,
      authenticationError: (message) => messageToShow = message,
      accountNotActivated: (message) => messageToShow = message,
      specificError: (message, errorCode) {
        final localizedMessage = ErrorCodeMapper.getUserMessage(
          errorCode,
          message,
        );

        // Special handling for ACCOUNT_NOT_ACTIVATED - show toast then redirect after 3s
        if (errorCode == 'ACCOUNT_NOT_ACTIVATED' &&
            onAccountNotActivated != null) {
          // Show toast first with custom positioning if provided
          show(context, localizedMessage, topOffset: topOffset);
          // Wait for toast to finish (3s) then redirect
          Future.delayed(const Duration(seconds: 3), () {
            if (context.mounted) {
              onAccountNotActivated();
            }
          });
          // Don't set messageToShow to avoid double toast
          return;
        }

        messageToShow = localizedMessage;
      },
      unknownError: (message) => messageToShow = message,
    );

    // Only show toast if we haven't already handled it specially
    if (messageToShow != null) {
      show(context, messageToShow!, topOffset: topOffset);
    }
  }
}
