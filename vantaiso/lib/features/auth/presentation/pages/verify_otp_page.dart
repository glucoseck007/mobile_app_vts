import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';
import '../../../../core/utils/success_toast.dart';
import '../../data/dtos/request/verify_request_dto.dart';
import '../../data/dtos/request/resend_otp_request_dto.dart';
import '../controller/auth_controller.dart';
import '../widgets/auth_widgets.dart';

class VerifyOtpPage extends ConsumerStatefulWidget {
  final String email;
  final bool autoSendOtp;

  const VerifyOtpPage({
    super.key,
    required this.email,
    this.autoSendOtp = false,
  });

  @override
  ConsumerState<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends ConsumerState<VerifyOtpPage> {
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  final _formKey = GlobalKey<FormState>();

  // Timer variables
  Timer? _countdownTimer;
  int _remainingSeconds = 180; // 3 minutes = 180 seconds
  bool _canResendOtp = false;

  @override
  void initState() {
    super.initState();

    // Automatically send OTP if this page is opened for account activation
    if (widget.autoSendOtp) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleResendOtp();
      });
    } else {
      // Start countdown timer only if not auto-sending OTP
      _startCountdownTimer();
    }
  }

  void _startCountdownTimer() {
    _remainingSeconds = 180; // Reset to 3 minutes
    _canResendOtp = false;

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _canResendOtp = true;
          timer.cancel();
        }
      });
    });
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  String get _otp =>
      _otpControllers.map((controller) => controller.text.trim()).join();

  bool get _isOtpComplete => _otp.length == 6;

  Future<void> _handleVerifyOtp() async {
    if (!_isOtpComplete) return;

    final verifyRequest = VerifyRequestDto(email: widget.email, otpCode: _otp);

    final success = await ref
        .read(authControllerProvider.notifier)
        .verifyOtp(context, verifyRequest);

    if (mounted && success) {
      // Show success toast
      SuccessToast.showVerificationSuccess(context);

      // Navigate to login page
      context.go('/auth/login');
    }
  }

  Future<void> _handleResendOtp() async {
    if (!_canResendOtp && !widget.autoSendOtp) return;

    // Clear all OTP input fields before resending
    for (var controller in _otpControllers) {
      controller.clear();
    }

    // Focus on the first input field
    _focusNodes[0].requestFocus();

    // Restart countdown timer
    _startCountdownTimer();

    // Trigger setState to update the UI
    setState(() {});

    final resendRequest = ResendOtpRequestDto(email: widget.email);
    await ref
        .read(authControllerProvider.notifier)
        .resendOtp(context, resendRequest);
  }

  void _onOtpChanged(String value, int index) {
    if (value.length == 1) {
      // Move to next field
      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        // Last field - hide keyboard
        _focusNodes[index].unfocus();
      }
    } else if (value.isEmpty && index > 0) {
      // Move to previous field on backspace
      _focusNodes[index - 1].requestFocus();
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              context.pop();
            } else {
              context.go('/auth/login');
            }
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.06,
            vertical: screenHeight * 0.12,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: screenHeight * 0.02),

                // Header
                Text(
                  'Xác thực OTP',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: screenHeight * 0.01),

                Text(
                  'Chúng tôi đã gửi mã 6 chữ số đến ${widget.email}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),

                if (!_canResendOtp) ...[
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    'Mã sẽ hết hạn sau: ${_formatTime(_remainingSeconds)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],

                SizedBox(height: screenHeight * 0.05),

                // OTP Input Fields
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(6, (index) => _buildOtpField(index)),
                ),

                SizedBox(height: screenHeight * 0.04),

                // Verify Button
                AuthButton(
                  text: 'Xác thực',
                  onPressed: _isOtpComplete && !authState.isLoading
                      ? _handleVerifyOtp
                      : null,
                  isLoading: authState.isLoading,
                ),

                SizedBox(height: screenHeight * 0.03),

                // Resend OTP
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Không nhận được mã? ",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (authState.isResendingOtp)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else if (_canResendOtp)
                      GestureDetector(
                        onTap: _handleResendOtp,
                        child: Text(
                          'Gửi lại',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                        ),
                      )
                    else
                      Text(
                        'Gửi lại (${_formatTime(_remainingSeconds)})',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),

                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOtpField(int index) {
    return Container(
      width: 45,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _otpControllers[index].text.isNotEmpty
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outline,
          width: _focusNodes[index].hasFocus ? 2 : 1,
        ),
        color: Theme.of(context).colorScheme.surface,
      ),
      child: TextFormField(
        controller: _otpControllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.onSurface,
        ),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(
          counterText: '',
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: (value) => _onOtpChanged(value, index),
      ),
    );
  }
}
