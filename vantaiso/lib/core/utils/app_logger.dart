import 'package:flutter/foundation.dart';

/// Centralized logger that only outputs in debug mode.
/// Replaces all bare `print()` calls throughout the codebase.
class AppLogger {
  AppLogger._();

  /// Debug-level message (development info, flow tracing).
  static void d(String message, [Object? tag]) {
    if (kDebugMode) {
      final prefix = tag != null ? '[$tag] ' : '';
      debugPrint('$prefix$message');
    }
  }

  /// Info-level message (important milestones).
  static void i(String message, [Object? tag]) {
    if (kDebugMode) {
      final prefix = tag != null ? '[$tag] ' : '';
      debugPrint('ℹ️  $prefix$message');
    }
  }

  /// Warning-level message (non-fatal unexpected state).
  static void w(String message, [Object? tag]) {
    if (kDebugMode) {
      final prefix = tag != null ? '[$tag] ' : '';
      debugPrint('⚠️  $prefix$message');
    }
  }

  /// Error-level message (failures, exceptions).
  static void e(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('❌ $message');
      if (error != null) debugPrint('   Error: $error');
      if (stackTrace != null) debugPrint('   Stack: $stackTrace');
    }
  }
}
