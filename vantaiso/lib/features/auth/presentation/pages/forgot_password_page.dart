import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vantaiso/core/localization/l10n.dart';
import 'package:vantaiso/core/utils/auth_validators.dart';
import 'package:vantaiso/features/auth/presentation/widgets/auth_widgets.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    return AuthValidators.validateEmail(value, context);
  }

  Future<void> _handleSendResetEmail() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Simulate API call for sending reset email
        await Future.delayed(const Duration(seconds: 2));

        if (mounted) {
          setState(() {
            _emailSent = true;
          });
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to send reset email: ${e.toString()}'),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  void _resendEmail() {
    setState(() {
      _emailSent = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.08, // 8% of screen width for margins
            vertical: screenHeight * 0.03, // 3% of screen height for top/bottom
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: screenHeight * 0.9, // Ensure full height utilization
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: screenHeight * 0.05),
                _buildLogo(screenWidth),
                SizedBox(height: screenHeight * 0.06),
                _emailSent
                    ? _buildSuccessContent(screenWidth, screenHeight)
                    : _buildResetForm(screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.04),
                _buildFooterLinks(screenWidth),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo(double screenWidth) {
    final l10n = S.of(context);
    final logoSize = (screenWidth * 0.25).clamp(80.0, 120.0);

    return Column(
      children: [
        Container(
          width: logoSize,
          height: logoSize,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.lock_reset,
            size: logoSize * 0.5,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        SizedBox(height: screenWidth * 0.04),
        Text(
          l10n?.forgot_password_title ?? 'Reset Password',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
            fontSize: (screenWidth * 0.06).clamp(20.0, 28.0),
          ),
        ),
      ],
    );
  }

  Widget _buildResetForm(double screenWidth, double screenHeight) {
    final l10n = S.of(context);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n?.forgot_password_subtitle ?? 'Forgot your password?',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: (screenWidth * 0.05).clamp(18.0, 24.0),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: screenHeight * 0.01),
          Text(
            l10n?.forgot_password_description ??
                'Enter your email address and we\'ll send you a reset link',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: (screenWidth * 0.035).clamp(12.0, 16.0),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: screenHeight * 0.04),

          // Email field
          AuthTextField(
            controller: _emailController,
            labelText: l10n?.forgot_password_email_label ?? 'Email Address',
            hintText:
                l10n?.forgot_password_email_hint ?? 'Enter your email address',
            prefixIcon: const Icon(Icons.email_outlined),
            validator: _validateEmail,
            keyboardType: TextInputType.emailAddress,
          ),
          SizedBox(height: screenHeight * 0.04),

          // Send Reset Email button
          AuthButton(
            text: l10n?.forgot_password_send_button ?? 'Send Reset Email',
            onPressed: _isLoading ? null : _handleSendResetEmail,
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessContent(double screenWidth, double screenHeight) {
    final l10n = S.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Success icon
        Container(
          width: (screenWidth * 0.25).clamp(80.0, 120.0),
          height: (screenWidth * 0.25).clamp(80.0, 120.0),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.email_outlined,
            size: (screenWidth * 0.12).clamp(40.0, 60.0),
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        SizedBox(height: screenHeight * 0.04),

        Text(
          l10n?.forgot_password_success_title ?? 'Check Your Email',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: (screenWidth * 0.06).clamp(20.0, 28.0),
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: screenHeight * 0.02),

        Text(
          l10n?.forgot_password_success_message ??
              'We\'ve sent a password reset link to',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            fontSize: (screenWidth * 0.035).clamp(12.0, 16.0),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),

        Text(
          _emailController.text.trim(),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: screenHeight * 0.01),

        Text(
          _emailController.text.trim(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w600,
            fontSize: (screenWidth * 0.04).clamp(14.0, 18.0),
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: screenHeight * 0.02),

        Text(
          l10n?.forgot_password_check_email_message ??
              'Please check your email and click on the link to reset your password.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            fontSize: (screenWidth * 0.035).clamp(12.0, 16.0),
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: screenHeight * 0.04),

        // Resend email link
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              l10n?.forgot_password_no_email ?? "Didn't receive it? ",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: (screenWidth * 0.035).clamp(12.0, 16.0),
              ),
            ),
            TextButton(
              onPressed: _resendEmail,
              child: Text(
                l10n?.forgot_password_resend ?? 'Resend',
                style: TextStyle(
                  fontSize: (screenWidth * 0.04).clamp(14.0, 18.0),
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFooterLinks(double screenWidth) {
    final l10n = S.of(context);

    return Column(
      children: [
        Text(
          l10n?.forgot_password_remember_password ?? "Remember your password?",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: (screenWidth * 0.035).clamp(12.0, 16.0),
          ),
        ),
        SizedBox(height: screenWidth * 0.02),
        TextButton(
          onPressed: () => context.go('/auth/login'),
          child: Text(
            l10n?.forgot_password_back_to_login ?? 'Back to Login',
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
