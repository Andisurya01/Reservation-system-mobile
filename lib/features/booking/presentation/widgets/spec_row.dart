import 'package:flutter/material.dart';
import 'package:reservation_system_mobile/core/theme/app_colors.dart';
import 'package:reservation_system_mobile/core/theme/app_text_styles.dart';

class SpecRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;

  const SpecRow({
    super.key,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppTextStyles.bodyMedium),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  // color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          const Divider(height: 1, 
          color: AppColors.border
          ),
      ],
    );
  }
}
