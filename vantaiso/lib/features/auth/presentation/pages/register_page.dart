import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vantaiso/core/localization/l10n.dart';
import 'package:vantaiso/core/utils/auth_validators.dart';
import 'package:vantaiso/core/utils/success_toast.dart';
import 'package:vantaiso/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:vantaiso/features/auth/data/dtos/request/register_request_dto.dart';
import '../controller/auth_controller.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  // Track if fields have been touched/edited
  // bool _emailTouched = false; // Email is now optional
  bool _phoneTouched = false;
  bool _usernameTouched = false;
  bool _passwordTouched = false;
  bool _confirmPasswordTouched = false;

  @override
  void initState() {
    super.initState();

    // Add listeners to track when fields are edited
    // Email is now optional - commented out
    // _emailController.addListener(() {
    //   if (!_emailTouched && _emailController.text.isNotEmpty) {
    //     setState(() => _emailTouched = true);
    //   }
    // });

    _phoneController.addListener(() {
      if (!_phoneTouched && _phoneController.text.isNotEmpty) {
        setState(() => _phoneTouched = true);
      }
    });

    _usernameController.addListener(() {
      if (!_usernameTouched && _usernameController.text.isNotEmpty) {
        setState(() => _usernameTouched = true);
      }
    });

    _passwordController.addListener(() {
      if (!_passwordTouched && _passwordController.text.isNotEmpty) {
        setState(() => _passwordTouched = true);
      }
      // Revalidate confirm password when password changes
      if (_confirmPasswordTouched &&
          _confirmPasswordController.text.isNotEmpty) {
        _formKey.currentState?.validate();
      }
    });

    _confirmPasswordController.addListener(() {
      if (!_confirmPasswordTouched &&
          _confirmPasswordController.text.isNotEmpty) {
        setState(() => _confirmPasswordTouched = true);
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Email is now optional - validation commented out
  // String? _validateEmail(String? value) {
  //   // Only show validation error if field has been touched or form is being submitted
  //   if (!_emailTouched && (value?.isEmpty ?? true)) {
  //     return null; // Don't show error until user interacts
  //   }
  //   return AuthValidators.validateEmail(value, context);
  // }

  String? _validatePhone(String? value) {
    // Only show validation error if field has been touched or form is being submitted
    if (!_phoneTouched && (value?.isEmpty ?? true)) {
      return null; // Don't show error until user interacts
    }
    return AuthValidators.validatePhone(value, context);
  }

  String? _validateUsername(String? value) {
    // Only show validation error if field has been touched or form is being submitted
    if (!_usernameTouched && (value?.isEmpty ?? true)) {
      return null; // Don't show error until user interacts
    }
    return AuthValidators.validateUsername(value, context);
  }

  String? _validatePassword(String? value) {
    // Only show validation error if field has been touched or form is being submitted
    if (!_passwordTouched && (value?.isEmpty ?? true)) {
      return null; // Don't show error until user interacts
    }
    return AuthValidators.validatePassword(value, context);
  }

  String? _validateConfirmPassword(String? value) {
    // Only show validation error if field has been touched or form is being submitted
    if (!_confirmPasswordTouched && (value?.isEmpty ?? true)) {
      return null; // Don't show error until user interacts
    }
    return AuthValidators.validatePasswordConfirmation(
      value,
      _passwordController.text.trim(),
      context,
    );
  }

  Future<void> _handleRegister() async {
    // Mark all fields as touched when attempting to submit
    setState(() {
      // _emailTouched = true; // Email is now optional
      _phoneTouched = true;
      _usernameTouched = true;
      _passwordTouched = true;
      _confirmPasswordTouched = true;
    });

    if (_formKey.currentState?.validate() ?? false) {
      final registerRequest = RegisterRequestDto(
        phone: _phoneController.text.trim(),
        username: _usernameController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final success = await ref
          .read(authControllerProvider.notifier)
          .register(context, registerRequest);

      // Handle navigation based on success
      if (mounted && success) {
        // Show success toast
        SuccessToast.showRegistrationSuccess(context);

        // TODO: Implement OTP verification feature later
        // Navigation to OTP verification is commented out for future development
        // Once OTP verification is implemented, uncomment the following lines:

        // Navigate to verify OTP page with phone parameter
        // context.go(
        //   '/auth/verify-otp?email=${Uri.encodeComponent(_phoneController.text.trim())}',
        // );

        // For now, redirect to login page after successful registration
        context.go('/auth/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/auth/login'),
          tooltip: 'Quay lại đăng nhập',
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.08, // 8% of screen width for margins
              vertical:
                  screenHeight * 0.03, // 3% of screen height for top/bottom
            ),
            child: Column(
              children: [
                SizedBox(height: screenHeight * 0.02),
                _buildLogo(screenWidth),
                SizedBox(height: screenHeight * 0.04),
                _buildRegisterForm(authState, screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.03),
                _buildFooterLinks(screenWidth),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooterLinks(double screenWidth) {
    final l10n = S.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          l10n?.register_already_have_account ?? "Already have an account?",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: (screenWidth * 0.035).clamp(12.0, 16.0),
          ),
        ),
        SizedBox(height: screenWidth * 0.02),
        TextButton(
          onPressed: () => context.go('/auth/login'),
          child: Text(
            l10n?.register_sign_in_link ?? 'Sign In',
            style: TextStyle(
              fontSize: (screenWidth * 0.04).clamp(14.0, 18.0),
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogo(double screenWidth) {
    final l10n = S.of(context);
    final logoSize = (screenWidth * 0.2).clamp(60.0, 100.0);

    return Column(
      children: [
        Container(
          width: logoSize,
          height: logoSize,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          child: ClipOval(
            child: Image.asset(
              'assets/logo.png',
              width: logoSize * 0.8,
              height: logoSize * 0.8,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                // Fallback to icon if image fails to load
                return Icon(
                  Icons.local_shipping,
                  size: logoSize * 0.5,
                  color: Theme.of(context).colorScheme.onPrimary,
                );
              },
            ),
          ),
        ),
        SizedBox(height: screenWidth * 0.03),
        Text(
          l10n?.register_button_create ?? 'Create Account',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
            fontSize: (screenWidth * 0.06).clamp(20.0, 28.0),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterForm(
    AuthState authState,
    double screenWidth,
    double screenHeight,
  ) {
    final l10n = S.of(context);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Email field - COMMENTED OUT: Email is now optional
          // AuthTextField(
          //   controller: _emailController,
          //   labelText: l10n?.register_input_email ?? 'Email',
          //   hintText: l10n?.register_hint_email ?? 'Enter your email address',
          //   prefixIcon: const Icon(Icons.email_outlined),
          //   validator: _validateEmail,
          //   keyboardType: TextInputType.emailAddress,
          //   onChanged: (value) {
          //     if (_emailTouched) {
          //       // Trigger validation after user has interacted with field
          //       _formKey.currentState?.validate();
          //     }
          //   },
          // ),
          // SizedBox(height: screenHeight * 0.02),

          // Phone field
          AuthTextField(
            controller: _phoneController,
            labelText: l10n?.register_input_phone ?? 'Phone Number',
            hintText: l10n?.register_hint_phone ?? 'Enter your phone number',
            prefixIcon: const Icon(Icons.phone_outlined),
            validator: _validatePhone,
            keyboardType: TextInputType.phone,
            onChanged: (value) {
              if (_phoneTouched) {
                // Trigger validation after user has interacted with field
                _formKey.currentState?.validate();
              }
            },
          ),
          SizedBox(height: screenHeight * 0.02),

          // Username field
          AuthTextField(
            controller: _usernameController,
            labelText: l10n?.register_input_username ?? 'Username',
            hintText: l10n?.register_hint_username ?? 'Choose a username',
            prefixIcon: const Icon(Icons.account_circle_outlined),
            validator: _validateUsername,
            keyboardType: TextInputType.text,
            onChanged: (value) {
              if (_usernameTouched) {
                // Trigger validation after user has interacted with field
                _formKey.currentState?.validate();
              }
            },
          ),
          SizedBox(height: screenHeight * 0.02),

          // Password field
          AuthTextField(
            controller: _passwordController,
            labelText: l10n?.register_input_password ?? 'Password',
            hintText: l10n?.register_hint_password ?? 'Create a password',
            obscureText: !_isPasswordVisible,
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () {
                setState(() {
                  _isPasswordVisible = !_isPasswordVisible;
                });
              },
            ),
            validator: _validatePassword,
            onChanged: (value) {
              if (_passwordTouched) {
                // Trigger validation after user has interacted with field
                _formKey.currentState?.validate();
              }
            },
          ),
          SizedBox(height: screenHeight * 0.02),

          // Confirm Password field
          AuthTextField(
            controller: _confirmPasswordController,
            labelText:
                l10n?.register_input_confirmPassword ?? 'Confirm Password',
            hintText:
                l10n?.register_hint_confirmPassword ?? 'Confirm your password',
            obscureText: !_isConfirmPasswordVisible,
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(
                _isConfirmPasswordVisible
                    ? Icons.visibility_off
                    : Icons.visibility,
              ),
              onPressed: () {
                setState(() {
                  _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                });
              },
            ),
            validator: _validateConfirmPassword,
            onChanged: (value) {
              if (_confirmPasswordTouched) {
                // Trigger validation after user has interacted with field
                _formKey.currentState?.validate();
              }
            },
          ),
          SizedBox(height: screenHeight * 0.04),

          // Register button
          AuthButton(
            text: l10n?.register_button_create ?? 'Create Account',
            onPressed: authState.isLoading ? null : _handleRegister,
            isLoading: authState.isLoading,
          ),
        ],
      ),
    );
  }
}
