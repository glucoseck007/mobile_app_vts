import 'package:flutter/material.dart';
import 'package:vantaiso/core/localization/l10n.dart';

/// Validation utility class for form fields
class AuthValidators {
  // Private constructor to prevent instantiation
  AuthValidators._();

  /// Validates required fields
  static String? validateRequired(String? value, BuildContext context) {
    if (value == null || value.trim().isEmpty) {
      return 'Trường này là bắt buộc';
    }
    return null;
  }

  /// Validates username field
  static String? validateUsername(String? value, BuildContext context) {
    // Check if field is required
    final requiredValidation = validateRequired(value, context);
    if (requiredValidation != null) return requiredValidation;

    // Check minimum length
    if (value!.trim().length < 3) {
      return 'Tên đăng nhập cần ít nhất 3 ký tự';
    }

    // Check for valid characters (alphanumeric, underscore, dot)
    if (!RegExp(r'^[a-zA-Z0-9._]+$').hasMatch(value.trim())) {
      return 'Tên đăng nhập chỉ được chứa chữ cái, số, dấu chấm và gạch dưới';
    }

    return null;
  }

  /// Validates password field
  static String? validatePassword(String? value, BuildContext context) {
    // Check if field is required
    final requiredValidation = validateRequired(value, context);
    if (requiredValidation != null) return requiredValidation;

    // Check minimum length
    if (value!.length < 6) {
      return 'Mật khẩu cần ít nhất 6 ký tự';
    }

    return null;
  }

  /// Validates password confirmation field
  static String? validatePasswordConfirmation(
    String? value,
    String originalPassword,
    BuildContext context,
  ) {
    // Check if field is required
    final requiredValidation = validateRequired(value, context);
    if (requiredValidation != null) return requiredValidation;

    // Check if passwords match
    if (value != originalPassword) {
      return 'Mật khẩu xác nhận không khớp';
    }

    return null;
  }

  /// Validates email field
  static String? validateEmail(String? value, BuildContext context) {
    // Check if field is required
    final requiredValidation = validateRequired(value, context);
    if (requiredValidation != null) return requiredValidation;

    // Check email format
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value!.trim())) {
      return 'Email cần chứa @ và tên miền (user@example.com)';
    }

    return null;
  }

  /// Validates phone number field
  static String? validatePhone(String? value, BuildContext context) {
    // Check if field is required
    final requiredValidation = validateRequired(value, context);
    if (requiredValidation != null) return requiredValidation;

    // Remove spaces, dashes, parentheses for validation
    final cleanPhone = value!.replaceAll(RegExp(r'[\s\-\(\)]'), '');

    // Check if it's a Vietnamese phone number (10 digits starting with 0, or 9 digits)
    if (!RegExp(r'^(0[3|5|7|8|9])[0-9]{8}$').hasMatch(cleanPhone) &&
        !RegExp(r'^[3|5|7|8|9][0-9]{8}$').hasMatch(cleanPhone)) {
      return 'Số điện thoại cần 10 số và bắt đầu bằng 03, 05, 07, 08, 09';
    }

    return null;
  }

  /// Validates full name field
  static String? validateFullName(String? value, BuildContext context) {
    // Check if field is required
    final requiredValidation = validateRequired(value, context);
    if (requiredValidation != null) return requiredValidation;

    final l10n = S.of(context);

    // Check minimum length
    if (value!.trim().length < 2) {
      return l10n?.validation_full_name_min_length ??
          'Full name must be at least 2 characters';
    }

    // Check for valid characters (letters, spaces, common name characters)
    if (!RegExp(r"^[a-zA-ZÀ-ỹ\s\-'.]+$").hasMatch(value.trim())) {
      return l10n?.validation_full_name_invalid_chars ??
          'Full name can only contain letters, spaces and common name characters';
    }

    return null;
  }

  /// Validates login password (less strict than registration password)
  static String? validateLoginPassword(String? value, BuildContext context) {
    // Check if field is required
    final requiredValidation = validateRequired(value, context);
    if (requiredValidation != null) return requiredValidation;

    // For login, we just check if it's not empty (no minimum length check)
    return null;
  }

  /// Validates login identifier (email or username) - no format validation
  static String? validateLoginIdentifier(String? value, BuildContext context) {
    // Check if field is required
    final requiredValidation = validateRequired(value, context);
    if (requiredValidation != null) return requiredValidation;

    // For login, accept any non-empty value (could be email or username)
    return null;
  }
}
