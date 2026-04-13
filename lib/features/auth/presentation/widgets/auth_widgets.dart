import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_dimensions.dart';

/// AuthHeader — icon + title + subtitle yang konsisten di semua auth screen
class AuthHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const AuthHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Icon container
        Container(
          width: AppDimensions.iconBgSize,
          height: AppDimensions.iconBgSize,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Icon(
            icon,
            size: 28,
            color: AppColors.primary,
          ),
        ),

        const SizedBox(height: AppSpacing.xl),

        // Title
        Text(
          title,
          style: AppTextStyles.displayMedium,
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: AppSpacing.sm),

        // Subtitle
        Text(
          subtitle,
          style: AppTextStyles.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// AuthScaffold — wrapper untuk semua auth screen
/// Konsisten: scroll, padding, back button behavior
class AuthScaffold extends StatelessWidget {
  final Widget child;
  final bool showBackButton;
  final String? title; // untuk AppBar di inner screens
  final Color? backgroundColor;

  const AuthScaffold({
    super.key,
    required this.child,
    this.showBackButton = false,
    this.title,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor ?? AppColors.background,
      appBar: showBackButton
          ? AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                onPressed: () => Navigator.of(context).pop(),
              ),
              title: title != null
                  ? Text(
                      title!.toUpperCase(),
                      style: AppTextStyles.labelSmall.copyWith(
                        letterSpacing: 1.5,
                        color: AppColors.textSecondary,
                      ),
                    )
                  : null,
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.horizontalPadding,
            vertical: AppSpacing.xl,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Divider dengan label "OR" di tengah
class AppDividerWithLabel extends StatelessWidget {
  final String label;
  const AppDividerWithLabel({super.key, this.label = 'OR'});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
          child: Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              letterSpacing: 1,
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}
