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

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  // Track touched fields untuk validasi on-blur
  bool _emailTouched = false;
  bool _passwordTouched = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (!_emailTouched) return null;
    if (value == null || value.trim().isEmpty) return 'Email tidak boleh kosong';
    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(value.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (!_passwordTouched) return null;
    if (value == null || value.isEmpty) return 'Password tidak boleh kosong';
    return null;
  }

  Future<void> _login() async {
    setState(() {
      _emailTouched = true;
      _passwordTouched = true;
    });

    if (_validateEmail(_emailController.text) != null ||
        _validatePassword(_passwordController.text) != null) {
      return;
    }

    final authNotifier = ref.read(authProvider.notifier);
    await ref.read(loginProvider.notifier).login(
      email: _emailController.text,
      password: _passwordController.text,
      authNotifier: authNotifier,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen login state untuk side effects
    ref.listen<LoginState>(loginProvider, (_, state) {
      if (state is LoginSuccess) {
        // Navigate berdasarkan role
        final role = state.user.role;
        if (role == 'ADMIN') {
          context.go('/admin/dashboard');
        } else if (role == 'DRIVER') {
          context.go('/driver/dashboard');
        } else {
          context.go('/employee/dashboard');
        }
      } else if (state is LoginFailure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.failure.message),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
        );
      }
    });

    final loginState = ref.watch(loginProvider);
    final isLoading = loginState is LoginLoading;
    final serverError = loginState is LoginFailure ? loginState.failure.message : null;

    return AuthScaffold(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const AuthHeader(
              icon: Icons.inbox_outlined,
              title: 'Welcome Back',
              subtitle: 'Log in to your account to manage and book your company assets.',
            ),

            const SizedBox(height: AppSpacing.xxxl),

            // Email field
            AppTextField(
              label: 'Email Address',
              hint: 'name@company.com',
              controller: _emailController,
              focusNode: _emailFocus,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: _validateEmail,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _passwordFocus.requestFocus(),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Password field
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Password', style: AppTextStyles.labelMedium),
                    GestureDetector(
                      onTap: () => context.push('/forgot-password'),
                      child: const Text(
                        'Forgot Password?',
                        style: AppTextStyles.linkSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                AppPasswordField(
                  label: '',
                  hint: '••••••••',
                  controller: _passwordController,
                  focusNode: _passwordFocus,
                  textInputAction: TextInputAction.done,
                  validator: _validatePassword,
                  onChanged: (_) {
                    setState(() => _passwordTouched = true);
                  },
                  onSubmitted: (_) => _login(),
                  errorText: serverError,
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xl),

            // Sign In button
            AppButton(
              label: 'Sign In',
              onPressed: _login,
              isLoading: isLoading,
            ),

            const SizedBox(height: AppSpacing.xl),

            // OR divider
            const AppDividerWithLabel(),

            const SizedBox(height: AppSpacing.xl),

            // Google button
            AppSocialButton(
              label: 'Continue with Google',
              icon: Image.network(
                'https://www.google.com/favicon.ico',
                width: 18,
                height: 18,
                errorBuilder: (_, __, ___) => const Icon(Icons.g_mobiledata, size: 20),
              ),
              onPressed: () {
                // TODO: Implement Google SSO
              },
            ),

            const SizedBox(height: AppSpacing.xl),

            // Register link
            Center(
              child: RichText(
                text: TextSpan(
                  text: "Don't have an account? ",
                  style: AppTextStyles.bodyMedium,
                  children: [
                    WidgetSpan(
                      child: GestureDetector(
                        onTap: () => context.push('/register'),
                        child: const Text(
                          'Request access',
                          style: AppTextStyles.link,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xxxl),

            // Bottom decorative icons (dari desain)
            _BottomAssetIcons(),
          ],
        ),
      ),
    );
  }
}

class _BottomAssetIcons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _AssetIcon(icon: Icons.laptop_outlined),
          const SizedBox(width: AppSpacing.xl),
          _AssetIcon(icon: Icons.directions_car_outlined),
          const SizedBox(width: AppSpacing.xl),
          _AssetIcon(icon: Icons.meeting_room_outlined),
          const SizedBox(width: AppSpacing.xl),
          _AssetIcon(icon: Icons.devices_other_outlined),
        ],
      ),
    );
  }
}

class _AssetIcon extends StatelessWidget {
  final IconData icon;
  const _AssetIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Icon(icon, size: 22, color: AppColors.textHint);
  }
}