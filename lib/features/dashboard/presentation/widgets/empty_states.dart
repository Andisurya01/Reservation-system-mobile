import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class EmptyActiveBookings extends StatelessWidget {
  final VoidCallback onNewBooking;

  const EmptyActiveBookings({super.key, required this.onNewBooking});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.calendar_today_outlined,
            size: 40,
            color: AppColors.border,
          ),
          const SizedBox(height: 12),
          const Text('Tidak ada booking aktif',
              style: AppTextStyles.labelLarge),
          const SizedBox(height: 4),
          const Text(
            'Buat booking baru untuk meminjam resource.',
            style: AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onNewBooking,
              child: const Text('Buat Booking'),
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyDriverSchedule extends StatelessWidget {
  const EmptyDriverSchedule({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.event_available_outlined,
            size: 40,
            color: AppColors.border,
          ),
          SizedBox(height: 12),
          Text('Tidak ada jadwal', style: AppTextStyles.labelLarge),
          SizedBox(height: 4),
          Text(
            'Booking yang ditugaskan kepada kamu\nakan muncul di sini.',
            style: AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}