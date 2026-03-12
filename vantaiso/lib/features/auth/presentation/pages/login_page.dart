import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vantaiso/core/localization/l10n.dart';
import 'package:vantaiso/core/utils/auth_validators.dart';
import 'package:vantaiso/core/utils/success_toast.dart';
import 'package:vantaiso/features/auth/data/dtos/request/login_request_dto.dart';
import 'package:vantaiso/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:vantaiso/features/home/presentation/home_page.dart';
import '../controller/auth_controller.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  // Track if login button has been clicked at least once
  bool _hasAttemptedLogin = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateIdentifier(String? value) {
    // Only show validation error if login button has been clicked at least once
    if (!_hasAttemptedLogin) {
      return null; // Don't show error until user attempts to login
    }
    return AuthValidators.validateLoginIdentifier(value, context);
  }

  String? _validatePassword(String? value) {
    // Only show validation error if login button has been clicked at least once
    if (!_hasAttemptedLogin) {
      return null; // Don't show error until user attempts to login
    }
    return AuthValidators.validateLoginPassword(value, context);
  }

  Future<void> _handleLogin() async {
    // Mark that login has been attempted at least once
    setState(() {
      _hasAttemptedLogin = true;
    });

    if (_formKey.currentState?.validate() ?? false) {
      final loginRequest = LoginRequestDto(
        identifier: _identifierController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final success = await ref
          .read(authControllerProvider.notifier)
          .login(context, loginRequest);

      // Handle navigation based on success - check if widget is still mounted
      if (mounted && success) {
        // Reset home page state to ensure clean state after login
        resetHomePageState(ref);

        SuccessToast.showLoginSuccess(context);
        context.go('/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      body: SafeArea(child: _buildMobileLayout(context, authState)),
    );
  }

  Widget _buildMobileLayout(BuildContext context, dynamic authState) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final l10n = S.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.08,
        vertical: screenHeight * 0.03,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: screenHeight * 0.9),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: screenHeight * 0.02),
            _buildLogo(screenWidth),
            SizedBox(height: screenHeight * 0.06),
            _buildLoginForm(authState),
            SizedBox(height: screenHeight * 0.02),
            _buildFooterLinks(screenWidth, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo(double screenWidth) {
    final l10n = S.of(context);
    final logoSize = (screenWidth * 0.25).clamp(
      80.0,
      120.0,
    ); // 25% of screen width, min 80, max 120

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
        SizedBox(height: screenWidth * 0.04),
        Text(
          l10n?.app_name.toUpperCase() ?? 'VTS',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
            fontSize: (screenWidth * 0.08).clamp(24.0, 32.0),
          ),
        ),
        SizedBox(height: screenWidth * 0.02),
        Text(
          l10n?.app_description ?? 'Vehicle Transportation System',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.secondary,
            fontSize: (screenWidth * 0.035).clamp(12.0, 16.0),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLoginForm(dynamic authState) {
    final l10n = S.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Email/Username field
          AuthTextField(
            controller: _identifierController,
            labelText: 'Tài khoản',
            hintText: 'Nhập email, số điện thoại hoặc tên đăng nhập',
            prefixIcon: const Icon(Icons.person_outline),
            validator: _validateIdentifier,
            keyboardType: TextInputType.text,
            onChanged: (value) {
              // Only trigger validation if login has been attempted at least once
              if (_hasAttemptedLogin) {
                _formKey.currentState?.validate();
              }
            },
          ),
          SizedBox(height: screenHeight * 0.02),

          // Password field
          AuthTextField(
            controller: _passwordController,
            labelText: l10n?.login_input_password ?? 'Password',
            hintText: l10n?.login_hint_password ?? 'Enter your password',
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
              // Only trigger validation if login has been attempted at least once
              if (_hasAttemptedLogin) {
                _formKey.currentState?.validate();
              }
            },
          ),
          SizedBox(height: screenHeight * 0.02),

          // Login button
          AuthButton(
            text: l10n?.login_button_login ?? 'Sign In',
            onPressed: authState.isLoading ? null : _handleLogin,
            isLoading: authState.isLoading,
          ),

          // Forgot password link
          Align(
            alignment: Alignment.center,
            child: TextButton(
              onPressed: () => context.push('/auth/forgot-password'),
              child: Text(
                l10n?.login_forgot_password ?? 'Forgot Password?',
                style: TextStyle(
                  fontSize: (screenWidth * 0.035).clamp(12.0, 16.0),
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterLinks(double screenWidth, S? l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          l10n?.login_no_account ?? "Don't have an account?",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: (screenWidth * 0.035).clamp(12.0, 16.0),
          ),
        ),
        SizedBox(height: screenWidth * 0.02),
        TextButton(
          onPressed: () => context.go('/auth/register'),
          child: Text(
            l10n?.login_button_register ?? 'Sign Up',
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
}
