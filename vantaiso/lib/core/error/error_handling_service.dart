import 'package:flutter/material.dart';
import '../utils/error_toast.dart';
import 'api_error.dart';
import 'error_dialog.dart';
import 'error_code_mapper.dart';

class ErrorHandlingService {
  static Future<void> handleError(
    BuildContext context,
    dynamic error, {
    String? fallbackMessage,
    VoidCallback? onRetry,
    VoidCallback? onResendActivation,
  }) async {
    if (!context.mounted) return;

    final apiError = _parseError(error, fallbackMessage);

    await apiError.when(
      networkError: (message) => ErrorDialog.show(
        context,
        title: 'Network Error',
        message: message,
        actionText: onRetry != null ? 'Retry' : null,
        onAction: onRetry,
      ),
      serverError: (message, statusCode) => ErrorDialog.show(
        context,
        title: 'Server Error',
        message: message,
        actionText: onRetry != null ? 'Retry' : null,
        onAction: onRetry,
      ),
      validationError: (message, fieldErrors) => ErrorDialog.show(
        context,
        title: 'Validation Error',
        message: _formatValidationMessage(message, fieldErrors),
      ),
      authenticationError: (message) => ErrorDialog.show(
        context,
        title: 'Authentication Error',
        message: message,
      ),
      accountNotActivated: (message) => ErrorDialog.showAccountActivationError(
        context,
        message: message,
        onResendActivation: onResendActivation,
      ),
      specificError: (message, errorCode) {
        final localizedMessage = ErrorCodeMapper.getUserMessage(
          errorCode,
          message,
        );
        ErrorToast.show(context, localizedMessage);
      },
      unknownError: (message) => ErrorDialog.show(
        context,
        title: 'Error',
        message: message,
        actionText: onRetry != null ? 'Retry' : null,
        onAction: onRetry,
      ),
    );
  }

  static ApiError _parseError(dynamic error, String? fallbackMessage) {
    if (error is ApiError) {
      return error;
    }

    if (error is Exception) {
      return ApiError.unknownError(message: error.toString());
    }

    return ApiError.unknownError(
      message: fallbackMessage ?? 'An unexpected error occurred.',
    );
  }

  static String _formatValidationMessage(
    String message,
    Map<String, List<String>>? fieldErrors,
  ) {
    if (fieldErrors == null || fieldErrors.isEmpty) {
      return message;
    }

    final buffer = StringBuffer(message);
    buffer.writeln('\n\nDetails:');

    fieldErrors.forEach((field, errors) {
      buffer.writeln('• ${field.toUpperCase()}: ${errors.join(', ')}');
    });

    return buffer.toString();
  }

  /// Handle errors in a try-catch block with automatic error display
  static Future<T?> handleAsyncOperation<T>(
    BuildContext context,
    Future<T> Function() operation, {
    String? errorMessage,
    VoidCallback? onRetry,
    VoidCallback? onResendActivation,
    bool showLoading = false,
  }) async {
    try {
      return await operation();
    } catch (error) {
      if (context.mounted) {
        await handleError(
          context,
          error,
          fallbackMessage: errorMessage,
          onRetry: onRetry,
          onResendActivation: onResendActivation,
        );
      }
      return null;
    }
  }

  /// Show a simple error message without full error parsing
  static Future<void> showSimpleError(
    BuildContext context,
    String message, {
    String? title,
    VoidCallback? onAction,
    String? actionText,
  }) async {
    if (!context.mounted) return;

    await ErrorDialog.show(
      context,
      title: title ?? 'Error',
      message: message,
      actionText: actionText,
      onAction: onAction,
    );
  }
}
