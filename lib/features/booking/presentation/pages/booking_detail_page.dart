import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/booking_entity.dart';
import '../../domain/entities/resource_entity.dart';
import '../providers/booking_notifiers.dart';
import '../providers/booking_state.dart';
import '../widgets/booking_widgets.dart';

class BookingDetailPage extends ConsumerStatefulWidget {
  final int bookingId;

  const BookingDetailPage({super.key, required this.bookingId});

  @override
  ConsumerState<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends ConsumerState<BookingDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(bookingDetailProvider.notifier).load(widget.bookingId);
    });
  }

  String _formatDate(DateTime dt) =>
      DateFormat('MMMM dd, yyyy').format(dt.toLocal());

  String _formatTimeRange(DateTime start, DateTime end) {
    final s   = DateFormat('hh:mm a').format(start.toLocal());
    final e   = DateFormat('hh:mm a').format(end.toLocal());
    final min = end.difference(start).inMinutes;
    return '$s - $e ($min mins)';
  }

  void _showSnack(String msg, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<BookingActionState>(bookingActionProvider, (_, state) {
      if (state is BookingActionSuccess) {
        ref.read(bookingDetailProvider.notifier).update(state.booking);
        _showSnack('Status booking berhasil diperbarui', isError: false);
      } else if (state is BookingActionFailure) {
        _showSnack(state.failure.message);
      }
    });

    final state = ref.watch(bookingDetailProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Booking Details')),
      body: switch (state) {
        BookingDetailLoading() => const Center(child: CircularProgressIndicator()),
        BookingDetailFailure(:final failure) => EmptyState(
            icon: Icons.error_outline,
            title: 'Gagal memuat',
            subtitle: failure.message,
            actionLabel: 'Coba lagi',
            onAction: () => ref.read(bookingDetailProvider.notifier).load(widget.bookingId),
          ),
        BookingDetailSuccess(:final booking) => _BookingDetailContent(booking: booking),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _BookingDetailContent extends ConsumerWidget {
  final BookingEntity booking;
  const _BookingDetailContent({required this.booking});

  String _formatDate(DateTime dt) =>
      DateFormat('MMMM dd, yyyy').format(dt.toLocal());

  String _formatTimeRange(DateTime start, DateTime end) {
    final s   = DateFormat('hh:mm a').format(start.toLocal());
    final e   = DateFormat('hh:mm a').format(end.toLocal());
    final min = end.difference(start).inMinutes;
    return '$s - $e ($min mins)';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actionState = ref.watch(bookingActionProvider);
    final isActing    = actionState is BookingActionLoading;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress bar
          BookingProgressBar(status: booking.status),
          const SizedBox(height: 20),

          // Resource card
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero image
                Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  ),
                  child: Icon(
                    booking.isVehicleBooking
                        ? Icons.directions_car_outlined
                        : Icons.meeting_room_outlined,
                    size: 56,
                    color: AppColors.border,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(booking.resource.name, style: AppTextStyles.headingLarge),
                      if (booking.isRoomBooking) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined,
                                size: 14, color: AppColors.iconSecondary),
                            const SizedBox(width: 4),
                            Text('See location', style: AppTextStyles.bodyMedium),
                          ],
                        ),
                      ],
                      if (booking.assignedVehicle != null) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            _Tag('${booking.assignedVehicle!.capacity} SEATS'),
                            _Tag(booking.assignedVehicle!.plateNumber),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Reservation info
          const Text('Reservation Info', style: AppTextStyles.headingMedium),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value: _formatDate(booking.startDate),
                ),
                const SizedBox(height: 14),
                InfoRow(
                  icon: Icons.access_time_outlined,
                  label: 'Time Slot',
                  value: _formatTimeRange(booking.startDate, booking.endDate),
                ),
                const SizedBox(height: 14),
                InfoRow(
                  icon: Icons.description_outlined,
                  label: 'Purpose',
                  value: booking.purpose,
                ),
              ],
            ),
          ),

          // Assigned driver (if vehicle booking)
          if (booking.assignedDriver != null) ...[
            const SizedBox(height: 20),
            const Text('Assigned Driver', style: AppTextStyles.headingMedium),
            const SizedBox(height: 12),
            _DriverCard(driver: booking.assignedDriver!),
          ],

          const SizedBox(height: 24),

          // Action buttons based on status
          _ActionButtons(booking: booking, isLoading: isActing),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _ActionButtons extends ConsumerWidget {
  final BookingEntity booking;
  final bool isLoading;

  const _ActionButtons({required this.booking, required this.isLoading});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // COMPLETED — show rate button
    if (booking.status == BookingStatus.completed &&
        booking.isVehicleBooking) {
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => context.push(
                '/booking/${booking.id}/rate',
                extra: booking,
              ),
              child: const Text('Rate Your Experience'),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your feedback helps us improve our facility management and services.',
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    // APPROVED — driver/custodian can start
    if (booking.status == BookingStatus.approved) {
      final canStart = booking.canStartNow;
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: canStart && !isLoading
                  ? () => ref.read(bookingActionProvider.notifier).start(booking.id)
                  : null,
              icon: isLoading
                  ? const SizedBox(
                      width: 16, height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.play_arrow, size: 18),
              label: const Text('Start Trip'),
            ),
          ),
          if (!canStart) ...[
            const SizedBox(height: 6),
            const Text(
              'Tombol aktif 30 menit sebelum jadwal mulai.',
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () {},
              child: const Text('Report Issue'),
            ),
          ),
        ],
      );
    }

    // ONGOING — complete button
    if (booking.status == BookingStatus.ongoing) {
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: isLoading
              ? null
              : () => ref.read(bookingActionProvider.notifier).complete(booking.id),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
          child: isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text('Complete Booking'),
        ),
      );
    }

    // PENDING — cancel
    if (booking.status == BookingStatus.pending) {
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
              ),
              child: const Text('Cancel Booking'),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Bookings can be cancelled up to 30 minutes before the start time.',
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}

class _DriverCard extends StatelessWidget {
  final AssignedDriverEntity driver;
  const _DriverCard({required this.driver});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primaryLight,
            child: Text(
              driver.name.substring(0, 2).toUpperCase(),
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(driver.name, style: AppTextStyles.labelLarge),
                Text('Driver', style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.phone_outlined, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
    );
  }
}