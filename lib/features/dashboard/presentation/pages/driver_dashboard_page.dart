import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:reservation_system_mobile/core/widgets/app_bottom_nav.dart';
import 'package:reservation_system_mobile/features/dashboard/presentation/widgets/widgets.dart';
import '../../../../core/theme/app_colors.dart';
// import '../../../../core/theme/app_text_styles.dart';
// import '../../../../core/router/app_routes.dart';
import '../../../../features/auth/presentation/providers/auth_notifiers.dart';
import '../../../../features/auth/presentation/providers/auth_state.dart';
import '../../../../features/booking/presentation/providers/booking_notifiers.dart';
import '../../../../features/booking/presentation/providers/booking_state.dart';
import '../../../../features/booking/presentation/widgets/booking_widgets.dart';
import '../../../../features/booking/domain/entities/booking_entity.dart';

class DriverDashboardPage extends ConsumerStatefulWidget {
  const DriverDashboardPage({super.key});

  @override
  ConsumerState<DriverDashboardPage> createState() =>
      _DriverDashboardPageState();
}

class _DriverDashboardPageState extends ConsumerState<DriverDashboardPage> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(myBookingsProvider.notifier).loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _DriverHomeTab(),
      const _DriverBookingsTab(),
      const _DriverHistoryTab(),
      // const _ProfileTab(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: AppBottomNav(
  selectedIndex: _selectedIndex,
  items: const [
    NavItem(icon: Icons.home_outlined,
        activeIcon: Icons.home, label: 'Dashboard'),
    NavItem(icon: Icons.calendar_month_outlined,
        activeIcon: Icons.calendar_month, label: 'Booking'),
    NavItem(icon: Icons.bookmark_outline,
        activeIcon: Icons.bookmark, label: 'My Booking'),
    NavItem(icon: Icons.person_outline,
        activeIcon: Icons.person, label: 'Profile'),
  ],
  onTap: (i) => setState(() => _selectedIndex = i),
),
    );
  }
}

class _DriverHomeTab extends ConsumerWidget {
  const _DriverHomeTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState    = ref.watch(authProvider);
    final bookingState = ref.watch(myBookingsProvider);
    final userName     = authState is AuthAuthenticated
        ? authState.user.name.split(' ').first : 'Driver';

    final allBookings = bookingState is MyBookingsSuccess
        ? bookingState.bookings : <BookingEntity>[];

    final activeBookings = allBookings.where((b) => b.status.isActive).toList();
    final todayBookings  = allBookings.where((b) {
      final now = DateTime.now();
      return b.startDate.year == now.year &&
             b.startDate.month == now.month &&
             b.startDate.day == now.day;
    }).toList();

    final ongoingBooking = activeBookings
        .where((b) => b.status == BookingStatus.ongoing)
        .firstOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1E40AF), AppColors.primary],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Halo, $userName 🚗',
                              style: const TextStyle(
                                color: Colors.white, fontSize: 20,
                                fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat('EEEE, d MMM yyyy').format(DateTime.now()),
                              style: const TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6, height: 6,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF4ADE80),
                                      shape: BoxShape.circle),
                                  ),
                                  const SizedBox(width: 6),
                                  const Text('Aktif',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 12,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Icon(Icons.directions_car,
                            size: 56, color: Colors.white24),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([

                // Stats
                Row(
                  children: [
                    StatCard(
                      icon: Icons.today_outlined,
                      label: 'Hari Ini',
                      value: '${todayBookings.length}',
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    StatCard(
                      icon: Icons.pending_outlined,
                      label: 'Menunggu',
                      value: '${activeBookings.where((b) => b.status == BookingStatus.approved).length}',
                      color: const Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 12),
                    StatCard(
                      icon: Icons.play_circle_outline,
                      label: 'Berjalan',
                      value: '${activeBookings.where((b) => b.status == BookingStatus.ongoing).length}',
                      color: AppColors.success,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Active trip card
                if (ongoingBooking != null) ...[
                  const SectionHeader(title: 'Trip Aktif'),
                  const SizedBox(height: 10),
                  OngoingCard(booking: ongoingBooking, isDriver: true),
                  const SizedBox(height: 20),
                ],

                // Today's bookings
                SectionHeader(
                  title: 'Jadwal Hari Ini',
                  actionLabel: todayBookings.isEmpty ? null : 'Semua',
                  onAction: () {},
                ),
                const SizedBox(height: 12),

                if (bookingState is MyBookingsLoading)
                  const Center(child: CircularProgressIndicator())
                else if (todayBookings.isEmpty)
                  const EmptyDriverSchedule()
                else
                  ...todayBookings.map((b) => MiniBookingCard(booking: b)),

                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverBookingsTab extends ConsumerWidget {
  const _DriverBookingsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(myBookingsProvider);
    final bookings = state is MyBookingsSuccess
        ? state.bookings.where((b) => b.status.isActive).toList()
        : <BookingEntity>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Booking Masuk')),
      body: switch (state) {
        MyBookingsLoading() => const Center(child: CircularProgressIndicator()),
        MyBookingsFailure(:final failure) => EmptyState(
            icon: Icons.wifi_off_outlined,
            title: 'Gagal memuat',
            subtitle: failure.message,
            actionLabel: 'Coba lagi',
            onAction: () => ref.read(myBookingsProvider.notifier).loadAll(),
          ),
        _ => bookings.isEmpty
            ? EmptyDriverSchedule()
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: bookings.length,
                itemBuilder: (_, i) =>
                    MiniBookingCard(booking: bookings[i], showFull: true),
              ),
      },
    );
  }
}

class _DriverHistoryTab extends ConsumerWidget {
  const _DriverHistoryTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(myBookingsProvider);
    final bookings = state is MyBookingsSuccess
        ? state.bookings.where((b) => b.status.isFinished).toList()
        : <BookingEntity>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('History Booking')),
      body: bookings.isEmpty
          ? const EmptyState(
              icon: Icons.history,
              title: 'Belum ada riwayat',
              subtitle: 'Riwayat trip yang sudah selesai akan muncul di sini.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: bookings.length,
              itemBuilder: (_, i) =>
                  MiniBookingCard(booking: bookings[i], showFull: true),
            ),
    );
  }
}