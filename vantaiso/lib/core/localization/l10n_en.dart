// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class SEn extends S {
  SEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Vehicle Registration';

  @override
  String get login_title => 'Login';

  @override
  String get login_input_email => 'Email';

  @override
  String get login_input_password => 'Password';

  @override
  String get login_hint_email => 'Enter your email';

  @override
  String get login_hint_password => 'Enter your password';

  @override
  String get login_button_login => 'Login';

  @override
  String get login_button_register => 'Sign up';

  @override
  String get register_title => 'Register';

  @override
  String get register_input_email => 'Email';

  @override
  String get register_input_phone => 'Phone Number';

  @override
  String get register_input_username => 'Username';

  @override
  String get register_input_password => 'Password';

  @override
  String get register_input_confirmPassword => 'Confirm Password';

  @override
  String get register_hint_email => 'Enter your email address';

  @override
  String get register_hint_phone => 'Enter your phone number';

  @override
  String get register_hint_username => 'Choose a username';

  @override
  String get register_hint_password => 'Create a password';

  @override
  String get register_hint_confirmPassword => 'Confirm your password';

  @override
  String get register_button_register => 'Register';

  @override
  String get register_button_backToLogin => 'Back to Login';

  @override
  String get validation_required => 'This field is required';

  @override
  String get validation_email_invalid => 'Invalid email format';

  @override
  String get validation_password_mismatch => 'Passwords do not match';

  @override
  String get validation_password_min_length =>
      'Password must be at least 8 characters';

  @override
  String get validation_phone_invalid => 'Invalid phone number format';

  @override
  String get validation_username_min_length =>
      'Username must be at least 3 characters';

  @override
  String get validation_username_invalid_chars =>
      'Username can only contain letters, numbers, dots and underscores';

  @override
  String get validation_full_name_min_length =>
      'Full name must be at least 2 characters';

  @override
  String get validation_full_name_invalid_chars =>
      'Full name can only contain letters, spaces and common name characters';

  @override
  String get app_name => 'Digital Transport';

  @override
  String get app_description => 'Digital Traffic - Digital Connection';

  @override
  String get login_subtitle => 'Sign in to your account';

  @override
  String get login_forgot_password => 'Forgot Password?';

  @override
  String get login_no_account => 'Don\'t have an account?';

  @override
  String get register_subtitle => 'Please fill in your information';

  @override
  String get register_button_create => 'Create Account';

  @override
  String get register_already_have_account => 'Already have an account?';

  @override
  String get register_sign_in_link => 'Sign In';

  @override
  String get forgot_password_title => 'Reset Password';

  @override
  String get forgot_password_subtitle => 'Forgot your password?';

  @override
  String get forgot_password_description =>
      'Enter your email address and we\'ll send you a reset link';

  @override
  String get forgot_password_email_label => 'Email Address';

  @override
  String get forgot_password_email_hint => 'Enter your email address';

  @override
  String get forgot_password_send_button => 'Send Reset Email';

  @override
  String get forgot_password_success_title => 'Check Your Email';

  @override
  String get forgot_password_success_message =>
      'We\'ve sent a password reset link to';

  @override
  String get forgot_password_check_email_message =>
      'Please check your email and click on the link to reset your password.';

  @override
  String get forgot_password_no_email => 'Didn\'t receive it? ';

  @override
  String get forgot_password_resend => 'Resend';

  @override
  String get forgot_password_back_to_login => 'Back to Login';

  @override
  String get forgot_password_success_instruction =>
      'Please check your email and click on the link to reset your password.';

  @override
  String get forgot_password_resend_question => 'Didn\'t receive it?';

  @override
  String get forgot_password_resend_button => 'Resend';

  @override
  String get forgot_password_remember_password => 'Remember your password?';

  @override
  String get common_back_to_login => 'Back to Login';

  @override
  String get error_invalid_password => 'Invalid password';

  @override
  String get error_invalid_email => 'Email does not exist';

  @override
  String get error_account_locked => 'Account has been locked';

  @override
  String get error_account_not_activated => 'Account has not been activated';

  @override
  String get error_invalid_credentials => 'Invalid login credentials';

  @override
  String get error_user_not_found => 'User not found';

  @override
  String get error_network => 'Network connection error';

  @override
  String get error_server => 'Server error';

  @override
  String get error_unknown => 'An error occurred';

  @override
  String get error => 'Error';
}
