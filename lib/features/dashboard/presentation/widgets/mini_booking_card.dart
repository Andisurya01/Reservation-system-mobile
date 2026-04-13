import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../booking/domain/entities/booking_entity.dart';
import '../../../booking/presentation/widgets/booking_widgets.dart';

class MiniBookingCard extends StatelessWidget {
  final BookingEntity booking;
  final bool showFull;

  const MiniBookingCard({
    super.key,
    required this.booking,
    this.showFull = false,
  });

  @override
  Widget build(BuildContext context) {
    final start = DateFormat('HH:mm').format(booking.startDate.toLocal());
    final end   = DateFormat('HH:mm').format(booking.endDate.toLocal());
    final date  = DateFormat('d MMM').format(booking.startDate.toLocal());

    return GestureDetector(
      onTap: () => context.push('/booking/${booking.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon resource
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                booking.isVehicleBooking
                    ? Icons.directions_car_outlined
                    : Icons.meeting_room_outlined,
                size: 20,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking.resource.name,
                    style: AppTextStyles.labelLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$date • $start – $end',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            // Status
            StatusBadge(status: booking.status, showDot: true),
          ],
        ),
      ),
    );
  }
}