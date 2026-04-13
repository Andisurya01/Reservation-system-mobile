import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../providers/auth_notifiers.dart';
import '../providers/auth_state.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_widgets.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  bool _touched = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    if (!_touched) return null;
    if (value == null || value.trim().isEmpty) return 'Email atau nomor HP tidak boleh kosong';
    return null;
  }

  Future<void> _submit() async {
    setState(() => _touched = true);
    if (_validate(_emailController.text) != null) return;

    await ref.read(forgotPasswordProvider.notifier).sendOtp(
      _emailController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ForgotPasswordState>(forgotPasswordProvider, (_, state) {
      if (state is ForgotPasswordSuccess) {
        context.push('/verify-otp', extra: state.email);
      } else if (state is ForgotPasswordFailure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.failure.message),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    final state = ref.watch(forgotPasswordProvider);
    final isLoading = state is ForgotPasswordLoading;

    return AuthScaffold(
      showBackButton: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthHeader(
            icon: Icons.history_outlined,
            title: 'Reset your password',
            subtitle: 'Choose your preferred method to receive a secure reset code.',
          ),

          const SizedBox(height: AppSpacing.xxxl),

          // Method selector — Email & WhatsApp tabs
          const _MethodSelector(),

          const SizedBox(height: AppSpacing.xl),

          // Email / WA input
          AppTextField(
            label: 'Email or WhatsApp Number',
            hint: 'e.g. name@email.com or +1...',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            validator: _validate,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
            prefixIcon: const Icon(
              Icons.alternate_email,
              size: 18,
              color: AppColors.iconSecondary,
            ),
          ),

          const SizedBox(height: AppSpacing.xxl),

          // Send button
          AppButton(
            label: 'Send Reset Code',
            onPressed: _submit,
            isLoading: isLoading,
            icon: const Icon(Icons.send, size: 16),
          ),

          const SizedBox(height: AppSpacing.xl),

          // Back to login
          Center(
            child: RichText(
              text: TextSpan(
                text: 'Remember your password? ',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
                children: [
                  WidgetSpan(
                    child: GestureDetector(
                      onTap: () => context.pop(),
                      child: const Text(
                        'Sign in',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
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

class _MethodSelector extends StatefulWidget {
  const _MethodSelector();

  @override
  State<_MethodSelector> createState() => _MethodSelectorState();
}

class _MethodSelectorState extends State<_MethodSelector> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MethodTab(
            icon: Icons.email_outlined,
            label: 'Email',
            isSelected: _selected == 0,
            onTap: () => setState(() => _selected = 0),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _MethodTab(
            icon: Icons.chat_bubble_outline,
            label: 'WhatsApp',
            isSelected: _selected == 1,
            onTap: () => setState(() => _selected = 1),
          ),
        ),
      ],
    );
  }
}

class _MethodTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _MethodTab({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? AppColors.primary : AppColors.iconSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}