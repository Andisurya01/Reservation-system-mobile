import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/booking_entity.dart';
import '../providers/booking_notifiers.dart';
import '../providers/booking_state.dart';
import '../widgets/booking_widgets.dart';

class MyBookingsPage extends ConsumerStatefulWidget {
  const MyBookingsPage({super.key});

  @override
  ConsumerState<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends ConsumerState<MyBookingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(myBookingsProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(myBookingsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Bookings'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: 'Active'), Tab(text: 'History')],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/resources'),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: switch (state) {
        MyBookingsLoading() => const Center(child: CircularProgressIndicator()),
        MyBookingsFailure(:final failure) => EmptyState(
            icon: Icons.wifi_off_outlined,
            title: 'Gagal memuat',
            subtitle: failure.message,
            actionLabel: 'Coba lagi',
            onAction: () => ref.read(myBookingsProvider.notifier).load(),
          ),
        MyBookingsSuccess(:final bookings) => TabBarView(
            controller: _tabController,
            children: [
              _BookingList(
                bookings: bookings.where((b) => b.status.isActive).toList(),
                emptyTitle: 'Belum ada booking aktif',
                emptySubtitle: 'Tekan tombol + untuk membuat booking baru.',
              ),
              _BookingList(
                bookings: bookings.where((b) => b.status.isFinished).toList(),
                emptyTitle: 'Belum ada riwayat',
                emptySubtitle: 'Riwayat booking selesai akan muncul di sini.',
              ),
            ],
          ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _BookingList extends StatelessWidget {
  final List<BookingEntity> bookings;
  final String emptyTitle;
  final String emptySubtitle;

  const _BookingList({
    required this.bookings,
    required this.emptyTitle,
    required this.emptySubtitle,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return EmptyState(
        icon: Icons.calendar_today_outlined,
        title: emptyTitle,
        subtitle: emptySubtitle,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (_, i) => _BookingCard(booking: bookings[i]),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingEntity booking;
  const _BookingCard({required this.booking});

  String _formatSchedule(DateTime start, DateTime end) {
    final date = DateFormat('MMM d').format(start.toLocal());
    final s    = DateFormat('HH:mm').format(start.toLocal());
    final e    = DateFormat('HH:mm').format(end.toLocal());
    return '$date, $s - $e';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/booking/${booking.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusBadge(status: booking.status),
                const Icon(Icons.more_horiz, color: AppColors.textSecondary),
              ],
            ),
            const SizedBox(height: 12),
            // Resource info
            Row(
              children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    booking.isVehicleBooking
                        ? Icons.directions_car_outlined
                        : Icons.meeting_room_outlined,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(booking.resource.name,
                          style: AppTextStyles.labelLarge,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined,
                              size: 12, color: AppColors.iconSecondary),
                          const SizedBox(width: 4),
                          Text(
                            _formatSchedule(booking.startDate, booking.endDate),
                            style: AppTextStyles.bodyMedium,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Bottom action row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Driver avatars if assigned
                if (booking.assignedDriver != null)
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: AppColors.primaryLight,
                        child: Text(
                          booking.assignedDriver!.name.substring(0, 1),
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.primary,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  )
                else
                  Text(booking.purpose,
                      style: AppTextStyles.bodyMedium,
                      overflow: TextOverflow.ellipsis),
                // CTA
                _CardAction(booking: booking),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardAction extends StatelessWidget {
  final BookingEntity booking;
  const _CardAction({required this.booking});

  @override
  Widget build(BuildContext context) {
    return switch (booking.status) {
      BookingStatus.pending => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(0, 34),
              ),
              child: const Text('Cancel', style: TextStyle(fontSize: 12)),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => context.push('/booking/${booking.id}'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(0, 34),
              ),
              child: const Text('Modify', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      BookingStatus.approved => TextButton(
          onPressed: () => context.push('/booking/${booking.id}'),
          child: const Text('View Details'),
        ),
      _ => TextButton(
          onPressed: () => context.push('/booking/${booking.id}'),
          child: const Text('View'),
        ),
    };
  }
}