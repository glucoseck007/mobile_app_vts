import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'l10n_en.dart';
import 'l10n_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of S
/// returned by `S.of(context)`.
///
/// Applications need to include `S.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'localization/l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: S.localizationsDelegates,
///   supportedLocales: S.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the S.supportedLocales
/// property.
abstract class S {
  S(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static S? of(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  static const LocalizationsDelegate<S> delegate = _SDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Vehicle Registration'**
  String get appTitle;

  /// Title of the login page
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login_title;

  /// Label for the email input field on login page
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get login_input_email;

  /// Label for the password input field on login page
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get login_input_password;

  /// Hint text for the email input field on login page
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get login_hint_email;

  /// Hint text for the password input field on login page
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get login_hint_password;

  /// Button text for login action
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login_button_login;

  /// Button text for navigating to registration
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get login_button_register;

  /// Title of the registration page
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register_title;

  /// Label for email input field
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get register_input_email;

  /// Label for phone number input field
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get register_input_phone;

  /// Label for username input field on registration page
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get register_input_username;

  /// Label for password input field on registration page
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get register_input_password;

  /// Label for confirm password input field
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get register_input_confirmPassword;

  /// Hint text for email input
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get register_hint_email;

  /// Hint text for phone input
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get register_hint_phone;

  /// Hint text for username input on registration page
  ///
  /// In en, this message translates to:
  /// **'Choose a username'**
  String get register_hint_username;

  /// Hint text for password input
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get register_hint_password;

  /// Hint text for confirm password input
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get register_hint_confirmPassword;

  /// Button text for registration action
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register_button_register;

  /// Button text for navigating back to login
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get register_button_backToLogin;

  /// Validation message when a required field is empty
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get validation_required;

  /// Validation message when email format is invalid
  ///
  /// In en, this message translates to:
  /// **'Invalid email format'**
  String get validation_email_invalid;

  /// Validation message when passwords are not the same
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get validation_password_mismatch;

  /// Validation message when password is too short
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get validation_password_min_length;

  /// Validation message when phone number format is invalid
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number format'**
  String get validation_phone_invalid;

  /// Validation message when username is too short
  ///
  /// In en, this message translates to:
  /// **'Username must be at least 3 characters'**
  String get validation_username_min_length;

  /// Validation message when username contains invalid characters
  ///
  /// In en, this message translates to:
  /// **'Username can only contain letters, numbers, dots and underscores'**
  String get validation_username_invalid_chars;

  /// Validation message when full name is too short
  ///
  /// In en, this message translates to:
  /// **'Full name must be at least 2 characters'**
  String get validation_full_name_min_length;

  /// Validation message when full name contains invalid characters
  ///
  /// In en, this message translates to:
  /// **'Full name can only contain letters, spaces and common name characters'**
  String get validation_full_name_invalid_chars;

  /// Short application name
  ///
  /// In en, this message translates to:
  /// **'Digital Transport'**
  String get app_name;

  /// Application slogan
  ///
  /// In en, this message translates to:
  /// **'Digital Traffic - Digital Connection'**
  String get app_description;

  /// Subtitle text on login page
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get login_subtitle;

  /// Forgot password link text on login page
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get login_forgot_password;

  /// Text asking if user has no account
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get login_no_account;

  /// Subtitle text on register page
  ///
  /// In en, this message translates to:
  /// **'Please fill in your information'**
  String get register_subtitle;

  /// Button text for creating account
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get register_button_create;

  /// Text asking if user already has account
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get register_already_have_account;

  /// Link text to go back to sign in
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get register_sign_in_link;

  /// Title for forgot password page
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get forgot_password_title;

  /// Subtitle for forgot password page
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgot_password_subtitle;

  /// Description text for forgot password process
  ///
  /// In en, this message translates to:
  /// **'Enter your email address and we\'ll send you a reset link'**
  String get forgot_password_description;

  /// Label for email input on forgot password page
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get forgot_password_email_label;

  /// Hint text for email input on forgot password page
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get forgot_password_email_hint;

  /// Button text to send password reset email
  ///
  /// In en, this message translates to:
  /// **'Send Reset Email'**
  String get forgot_password_send_button;

  /// Success title after sending reset email
  ///
  /// In en, this message translates to:
  /// **'Check Your Email'**
  String get forgot_password_success_title;

  /// Success message after sending reset email
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a password reset link to'**
  String get forgot_password_success_message;

  /// No description provided for @forgot_password_check_email_message.
  ///
  /// In en, this message translates to:
  /// **'Please check your email and click on the link to reset your password.'**
  String get forgot_password_check_email_message;

  /// No description provided for @forgot_password_no_email.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive it? '**
  String get forgot_password_no_email;

  /// No description provided for @forgot_password_resend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get forgot_password_resend;

  /// No description provided for @forgot_password_back_to_login.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get forgot_password_back_to_login;

  /// Instruction text after sending reset email
  ///
  /// In en, this message translates to:
  /// **'Please check your email and click on the link to reset your password.'**
  String get forgot_password_success_instruction;

  /// Question text for resending email
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive it?'**
  String get forgot_password_resend_question;

  /// Button text to resend reset email
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get forgot_password_resend_button;

  /// Text asking if user remembers password
  ///
  /// In en, this message translates to:
  /// **'Remember your password?'**
  String get forgot_password_remember_password;

  /// Common text to go back to login page
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get common_back_to_login;

  /// Error message for invalid password
  ///
  /// In en, this message translates to:
  /// **'Invalid password'**
  String get error_invalid_password;

  /// Error message for invalid email
  ///
  /// In en, this message translates to:
  /// **'Email does not exist'**
  String get error_invalid_email;

  /// Error message for locked account
  ///
  /// In en, this message translates to:
  /// **'Account has been locked'**
  String get error_account_locked;

  /// Error message for unactivated account
  ///
  /// In en, this message translates to:
  /// **'Account has not been activated'**
  String get error_account_not_activated;

  /// Error message for invalid credentials
  ///
  /// In en, this message translates to:
  /// **'Invalid login credentials'**
  String get error_invalid_credentials;

  /// Error message when user does not exist in the system
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get error_user_not_found;

  /// General network error from the system
  ///
  /// In en, this message translates to:
  /// **'Network connection error'**
  String get error_network;

  /// General server error
  ///
  /// In en, this message translates to:
  /// **'Server error'**
  String get error_server;

  /// General error when the cause cannot be identified
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get error_unknown;

  /// General title for error dialogs
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  Future<S> load(Locale locale) {
    return SynchronousFuture<S>(lookupS(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_SDelegate old) => false;
}

S lookupS(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return SEn();
    case 'vi':
      return SVi();
  }

  throw FlutterError(
    'S.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
