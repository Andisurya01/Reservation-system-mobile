import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:reservation_system_mobile/core/theme/app_dimensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/auth_notifiers.dart';
import '../providers/auth_state.dart';
import '../widgets/app_button.dart';
import '../widgets/auth_widgets.dart';

class VerifyOtpPage extends ConsumerStatefulWidget {
  final String email;
  const VerifyOtpPage({super.key, required this.email});

  @override
  ConsumerState<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends ConsumerState<VerifyOtpPage> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  int _resendSeconds = 59;
  Timer? _timer;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
    // Auto focus ke box pertama
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _resendSeconds = 59);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds <= 0) {
        timer.cancel();
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  String get _otpCode =>
      _controllers.map((c) => c.text).join();

  bool get _isComplete => _otpCode.length == 6;

  void _onDigitChanged(int index, String value) {
    setState(() => _hasError = false);

    if (value.length > 1) {
      // Handle paste — isi semua box
      final digits = value.replaceAll(RegExp(r'\D'), '');
      for (int i = 0; i < digits.length && i < 6; i++) {
        _controllers[i].text = digits[i];
      }
      if (digits.length >= 6) {
        _focusNodes[5].requestFocus();
      }
      return;
    }

    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }

    if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    setState(() {});
  }

  Future<void> _verify() async {
    if (!_isComplete) {
      setState(() => _hasError = true);
      return;
    }

    await ref.read(otpProvider.notifier).verifyOtp(
      email: widget.email,
      otpCode: _otpCode,
    );
  }

  void _resendOtp() {
    if (_resendSeconds > 0) return;
    ref.read(forgotPasswordProvider.notifier).sendOtp(widget.email);
    _startTimer();
  }

  String get _maskedEmail {
    final parts = widget.email.split('@');
    if (parts.length != 2) return widget.email;
    final name = parts[0];
    final masked = name.length > 2
        ? '${name.substring(0, 2)}${'•' * (name.length - 2)}'
        : name;
    return '+1 ($masked) ••• ••${parts[1].substring(parts[1].length - 2)}';
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<OtpState>(otpProvider, (_, state) {
      if (state is OtpSuccess) {
        context.push('/reset-password', extra: state.resetToken);
      } else if (state is OtpFailure) {
        setState(() => _hasError = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.failure.message),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    final state = ref.watch(otpProvider);
    final isLoading = state is OtpLoading;

    return AuthScaffold(
      showBackButton: true,
      title: 'VERIFICATION',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
           SizedBox(height: AppSpacing.base),

          // Icon
          Container(
            width: AppDimensions.iconBgSize,
            height: AppDimensions.iconBgSize,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: const Icon(
              Icons.upload_outlined,
              size: 28,
              color: AppColors.primary,
            ),
          ),

           SizedBox(height: AppSpacing.xl),

          const Text('Verify Your Number', style: AppTextStyles.displayMedium),

           SizedBox(height: AppSpacing.sm),

          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              text: "We've sent a 6-digit verification code to\n",
              style: AppTextStyles.bodyMedium,
              children: [
                TextSpan(
                  text: _maskedEmail,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: AppSpacing.xxxl),

          // OTP Input boxes
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(6, (index) => _OtpBox(
              controller: _controllers[index],
              focusNode: _focusNodes[index],
              hasError: _hasError,
              onChanged: (v) => _onDigitChanged(index, v),
            )),
          ),

           SizedBox(height: AppSpacing.base),

          // Error message
          if (_hasError)
             Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.base),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 12, color: AppColors.error),
                  SizedBox(width: 4),
                  Text(
                    'Kode OTP tidak valid. Coba lagi.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.error,
                    ),
                  ),
                ],
              ),
            ),

           SizedBox(height: AppSpacing.xl),

          // Resend
          GestureDetector(
            onTap: _resendSeconds <= 0 ? _resendOtp : null,
            child: RichText(
              text: TextSpan(
                text: "Didn't receive the code? ",
                style: AppTextStyles.bodyMedium,
                children: [
                  TextSpan(
                    text: _resendSeconds > 0
                        ? 'Resend in 0:${_resendSeconds.toString().padLeft(2, '0')}'
                        : 'Resend now',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: _resendSeconds > 0
                          ? AppColors.textSecondary
                          : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),

           SizedBox(height: AppSpacing.xxl),

          AppButton(
            label: 'Verify & Proceed',
            onPressed: _isComplete ? _verify : null,
            isLoading: isLoading,
          ),

           SizedBox(height: AppSpacing.xl),

          // Number pad
          _NumberPad(
            onDigit: (digit) {
              for (int i = 0; i < 6; i++) {
                if (_controllers[i].text.isEmpty) {
                  _controllers[i].text = digit;
                  _onDigitChanged(i, digit);
                  break;
                }
              }
            },
            onDelete: () {
              for (int i = 5; i >= 0; i--) {
                if (_controllers[i].text.isNotEmpty) {
                  _controllers[i].clear();
                  _focusNodes[i].requestFocus();
                  setState(() {});
                  break;
                }
              }
            },
          ),
        ],
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;
  final void Function(String) onChanged;

  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.hasError,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 54,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        showCursor: false,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          filled: true,
          fillColor: controller.text.isNotEmpty
              ? AppColors.primaryLight
              : AppColors.surface,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: BorderSide(
              color: hasError
                  ? AppColors.borderError
                  : controller.text.isNotEmpty
                      ? AppColors.primary
                      : AppColors.border,
              width: controller.text.isNotEmpty ? 1.5 : 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: BorderSide(
              color: hasError ? AppColors.borderError : AppColors.primary,
              width: 1.5,
            ),
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }
}

class _NumberPad extends StatelessWidget {
  final void Function(String digit) onDigit;
  final VoidCallback onDelete;

  const _NumberPad({required this.onDigit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildRow(['1', '2', '3']),
         SizedBox(height: AppSpacing.base),
        _buildRow(['4', '5', '6']),
         SizedBox(height: AppSpacing.base),
        _buildRow(['7', '8', '9']),
         SizedBox(height: AppSpacing.base),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const SizedBox(width: 72),
            _NumKey(label: '0', onTap: () => onDigit('0')),
            SizedBox(
              width: 72,
              height: 56,
              child: TextButton(
                onPressed: onDelete,
                child: const Icon(
                  Icons.backspace_outlined,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRow(List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: digits.map((d) => _NumKey(
        label: d,
        onTap: () => onDigit(d),
      )).toList(),
    );
  }
}

class _NumKey extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _NumKey({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 56,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w400,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}