import 'package:flutter/material.dart';

class SuccessToast {
  static void show(BuildContext context, String message) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: Colors.green.shade600,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: 100, // Higher from bottom compared to default
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  static void showSuccess(BuildContext context, String message) {
    show(context, message);
  }

  static void showRegistrationSuccess(BuildContext context) {
    show(context, "Đăng ký thành công!");
  }

  static void showVerificationSuccess(BuildContext context) {
    show(context, "Xác thực thành công!");
  }

  static void showLoginSuccess(BuildContext context) {
    show(context, "Đăng nhập thành công!");
  }

  static void showOtpResent(BuildContext context) {
    show(context, "OTP đã được gửi lại thành công!");
  }
}
