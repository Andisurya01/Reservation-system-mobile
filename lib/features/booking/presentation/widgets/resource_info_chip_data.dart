import 'package:flutter/material.dart';
import 'package:reservation_system_mobile/core/theme/app_colors.dart';

class ResourceInfoChipData {
  final IconData icon;
  final String value;
  final String sublabel;

  const ResourceInfoChipData({
    required this.icon,
    required this.value,
    required this.sublabel,
  });
}

class ResourceInfoChip extends StatelessWidget {
  final ResourceInfoChipData data;

  const ResourceInfoChip({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(data.icon, size: 22, color: AppColors.primary),
          const SizedBox(height: 6),
          Text(
            data.value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            data.sublabel,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
              letterSpacing: 0.3,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
