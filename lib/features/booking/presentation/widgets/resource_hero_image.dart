import 'package:flutter/material.dart';
import 'package:reservation_system_mobile/core/theme/app_colors.dart';

class ResourceHeroImage extends StatelessWidget {
  final IconData placeholderIcon;
  final String statusLabel;
  final bool isAvailable;
  final double height;

  const ResourceHeroImage({
    super.key,
    required this.placeholderIcon,
    required this.statusLabel,
    required this.isAvailable,
    this.height = 240,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Placeholder image area
          Container(
            color: AppColors.surfaceVariant,
            child: Icon(
              placeholderIcon,
              size: 72,
              color: AppColors.border,
            ),
          ),
          // Status badge overlay
          Positioned(
            top: 12,
            right: 12,
            child: _StatusOverlayBadge(
              label: statusLabel,
              isAvailable: isAvailable,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusOverlayBadge extends StatelessWidget {
  final String label;
  final bool isAvailable;

  const _StatusOverlayBadge({
    required this.label,
    required this.isAvailable,
  });

  @override
  Widget build(BuildContext context) {
    final color = isAvailable ? AppColors.success : const Color(0xFFF59E0B);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            isAvailable ? 'Available Now' : label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}