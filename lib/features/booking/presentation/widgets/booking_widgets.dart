import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/booking_entity.dart';

// ─── Status Badge ──────────────────────────────────────────────────────────

class StatusBadge extends StatelessWidget {
  final BookingStatus status;
  final bool showDot;

  const StatusBadge({super.key, required this.status, this.showDot = true});

  Color get _color => switch (status) {
    BookingStatus.pending   => const Color(0xFFF59E0B),
    BookingStatus.approved  => AppColors.primary,
    BookingStatus.ongoing   => AppColors.success,
    BookingStatus.completed => AppColors.success,
    BookingStatus.rejected  => AppColors.error,
    BookingStatus.cancelled => AppColors.textSecondary,
    BookingStatus.overdue   => AppColors.error,
  };

  Color get _bgColor => _color.withOpacity(0.12);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            status.label.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Resource Status Badge ─────────────────────────────────────────────────

class ResourceStatusChip extends StatelessWidget {
  final String label;
  final bool isAvailable;

  const ResourceStatusChip({
    super.key,
    required this.label,
    required this.isAvailable,
  });

  @override
  Widget build(BuildContext context) {
    final color = isAvailable ? AppColors.success : const Color(0xFFF59E0B);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6, height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}

// ─── Booking Progress Bar ──────────────────────────────────────────────────

class BookingProgressBar extends StatelessWidget {
  final BookingStatus status;

  const BookingProgressBar({super.key, required this.status});

  double get _progress => switch (status) {
    BookingStatus.pending   => 0.25,
    BookingStatus.approved  => 0.5,
    BookingStatus.ongoing   => 0.75,
    BookingStatus.completed => 1.0,
    BookingStatus.rejected  => 1.0,
    BookingStatus.cancelled => 1.0,
    BookingStatus.overdue   => 1.0,
  };

  Color get _color => switch (status) {
    BookingStatus.completed => AppColors.success,
    BookingStatus.rejected  => AppColors.error,
    BookingStatus.cancelled => AppColors.textSecondary,
    BookingStatus.overdue   => AppColors.error,
    _                       => AppColors.primary,
  };

  String get _subtitle => switch (status) {
    BookingStatus.pending   => 'Request submitted. Waiting for admin review.',
    BookingStatus.approved  => 'Booking approved. Ready to start.',
    BookingStatus.ongoing   => 'Booking is currently in progress.',
    BookingStatus.completed => 'This booking has successfully concluded.',
    BookingStatus.rejected  => 'Booking was rejected by admin.',
    BookingStatus.cancelled => 'Booking was cancelled.',
    BookingStatus.overdue   => 'Booking has exceeded its scheduled time.',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('CURRENT STATUS',
                style: AppTextStyles.labelSmall.copyWith(letterSpacing: 1)),
            StatusBadge(status: status),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: _progress,
            backgroundColor: AppColors.border,
            valueColor: AlwaysStoppedAnimation<Color>(_color),
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 6),
        Text(_subtitle, style: AppTextStyles.caption),
      ],
    );
  }
}

// ─── Info Row ──────────────────────────────────────────────────────────────

class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? iconColor;

  const InfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: iconColor ?? AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.caption),
              const SizedBox(height: 2),
              Text(value, style: AppTextStyles.labelLarge),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Section Header ────────────────────────────────────────────────────────

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.headingMedium),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            child: Text(actionLabel!, style: AppTextStyles.link),
          ),
      ],
    );
  }
}

// ─── Empty State ───────────────────────────────────────────────────────────

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, size: 32, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Text(title,
                style: AppTextStyles.headingMedium, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(subtitle,
                style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}