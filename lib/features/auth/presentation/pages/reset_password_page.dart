import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/auth_notifiers.dart';
import '../providers/auth_state.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_widgets.dart';

class ResetPasswordPage extends ConsumerStatefulWidget {
  final String resetToken;
  const ResetPasswordPage({super.key, required this.resetToken});

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();
  final _newPassFocus = FocusNode();
  final _confirmPassFocus = FocusNode();

  bool _newTouched = false;
  bool _confirmTouched = false;

  @override
  void dispose() {
    _newPassController.dispose();
    _confirmPassController.dispose();
    _newPassFocus.dispose();
    _confirmPassFocus.dispose();
    super.dispose();
  }

  String? _validateNew(String? value) {
    if (!_newTouched) return null;
    if (value == null || value.isEmpty) return 'Password baru tidak boleh kosong';
    if (value.length < 8) return 'Minimal 8 karakter';
    if (!value.contains(RegExp(r'[A-Z]'))) return 'Harus mengandung huruf kapital';
    if (!value.contains(RegExp(r'[0-9!@#$%^&*]')))
      return 'Harus mengandung angka atau simbol';
    return null;
  }

  String? _validateConfirm(String? value) {
    if (!_confirmTouched) return null;
    if (value == null || value.isEmpty) return 'Konfirmasi password tidak boleh kosong';
    if (value != _newPassController.text) return 'Password tidak cocok';
    return null;
  }

  Future<void> _submit() async {
    setState(() {
      _newTouched = true;
      _confirmTouched = true;
    });

    if (_validateNew(_newPassController.text) != null ||
        _validateConfirm(_confirmPassController.text) != null) {
      return;
    }

    await ref.read(resetPasswordProvider.notifier).resetPassword(
      resetToken: widget.resetToken,
      newPassword: _newPassController.text,
      confirmPassword: _confirmPassController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ResetPasswordState>(resetPasswordProvider, (_, state) {
      if (state is ResetPasswordSuccess) {
        // Show success dialog lalu ke login
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => _SuccessDialog(
            onContinue: () {
              context.go('/login');
            },
          ),
        );
      } else if (state is ResetPasswordFailure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.failure.message),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    final state = ref.watch(resetPasswordProvider);
    final isLoading = state is ResetPasswordLoading;

    return AuthScaffold(
      showBackButton: true,
      title: 'SECURITY SETTINGS',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthHeader(
            icon: Icons.history_outlined,
            title: 'Create new password',
            subtitle: 'Your new password must be different from any of your previously used passwords to keep your account secure.',
          ),

          const SizedBox(height: AppSpacing.xxxl),

          // New password
          AppPasswordField(
            label: 'New Password',
            controller: _newPassController,
            focusNode: _newPassFocus,
            textInputAction: TextInputAction.next,
            showStrengthIndicator: true,
            validator: _validateNew,
            onChanged: (_) => setState(() => _newTouched = true),
            onSubmitted: (_) => _confirmPassFocus.requestFocus(),
          ),

          const SizedBox(height: AppSpacing.xl),

          // Confirm password
          AppPasswordField(
            label: 'Confirm Password',
            controller: _confirmPassController,
            focusNode: _confirmPassFocus,
            textInputAction: TextInputAction.done,
            validator: _validateConfirm,
            onChanged: (_) => setState(() => _confirmTouched = true),
            onSubmitted: (_) => _submit(),
          ),

          const SizedBox(height: AppSpacing.xl),

          // Password guidelines
          const _PasswordGuidelines(),

          const SizedBox(height: AppSpacing.xxl),

          // Update button
          AppButton(
            label: 'Update Password',
            onPressed: _submit,
            isLoading: isLoading,
            icon: const Icon(Icons.arrow_forward, size: 16),
          ),

          const SizedBox(height: AppSpacing.xl),

          // Support link
          Center(
            child: RichText(
              text: TextSpan(
                text: 'Having trouble? ',
                style: AppTextStyles.bodyMedium,
                children: [
                  WidgetSpan(
                    child: GestureDetector(
                      onTap: () {
                        // TODO: open support
                      },
                      child: const Text(
                        'Contact Support',
                        style: AppTextStyles.linkSmall,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordGuidelines extends StatelessWidget {
  const _PasswordGuidelines();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, size: 14, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                'Password Guidelines',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const _GuidelineItem('Minimum 8 characters long'),
          const _GuidelineItem('At least one uppercase letter'),
          const _GuidelineItem('At least one number or special character'),
        ],
      ),
    );
  }
}

class _GuidelineItem extends StatelessWidget {
  final String text;
  const _GuidelineItem(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 4, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text(text, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _SuccessDialog extends StatelessWidget {
  final VoidCallback onContinue;
  const _SuccessDialog({required this.onContinue});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: const Icon(
                Icons.check,
                color: AppColors.success,
                size: 32,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Password Updated!',
              style: AppTextStyles.headingMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Password kamu berhasil diperbarui. Silakan login dengan password baru.',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(label: 'Back to Login', onPressed: onContinue),
          ],
        ),
      ),
    );
  }
}