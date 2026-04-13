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

class CustodianDashboardPage extends ConsumerStatefulWidget {
  const CustodianDashboardPage({super.key});

  @override
  ConsumerState<CustodianDashboardPage> createState() =>
      _CustodianDashboardPageState();
}

class _CustodianDashboardPageState
    extends ConsumerState<CustodianDashboardPage> {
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
      const _CustodianHomeTab(),
      const _CustodianBookingsTab(),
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

class _CustodianHomeTab extends ConsumerWidget {
  const _CustodianHomeTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState    = ref.watch(authProvider);
    final bookingState = ref.watch(myBookingsProvider);
    final userName     = authState is AuthAuthenticated
        ? authState.user.name.split(' ').first : 'Custodian';

    final allBookings = bookingState is MyBookingsSuccess
        ? bookingState.bookings : <BookingEntity>[];

    final roomBookings = allBookings
        .where((b) => b.resource.type.name == 'room')
        .toList();

    final todayRooms = roomBookings.where((b) {
      final now = DateTime.now();
      return b.startDate.year == now.year &&
             b.startDate.month == now.month &&
             b.startDate.day == now.day;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: const Color(0xFF7C3AED),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF6D28D9), Color(0xFF7C3AED)],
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
                              'Halo, $userName 🏢',
                              style: const TextStyle(
                                color: Colors.white, fontSize: 20,
                                fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat('EEEE, d MMM yyyy').format(DateTime.now()),
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 13),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${todayRooms.length} ruangan dijadwalkan hari ini',
                              style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                        const Icon(Icons.meeting_room,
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

                Row(
                  children: [
                    StatCard(
                      icon: Icons.today_outlined,
                      label: 'Hari Ini',
                      value: '${todayRooms.length}',
                      color: const Color(0xFF7C3AED),
                    ),
                    const SizedBox(width: 12),
                    StatCard(
                      icon: Icons.schedule_outlined,
                      label: 'Menunggu',
                      value: '${roomBookings.where((b) => b.status == BookingStatus.approved).length}',
                      color: const Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 12),
                    StatCard(
                      icon: Icons.check_circle_outline,
                      label: 'Selesai',
                      value: '${roomBookings.where((b) => b.status == BookingStatus.completed).length}',
                      color: AppColors.success,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                SectionHeader(
                  title: 'Jadwal Ruangan Hari Ini',
                  actionLabel: todayRooms.isEmpty ? null : 'Semua',
                  onAction: () {},
                ),
                const SizedBox(height: 12),

                if (bookingState is MyBookingsLoading)
                  const Center(child: CircularProgressIndicator())
                else if (todayRooms.isEmpty)
                  const EmptyState(
                    icon: Icons.meeting_room_outlined,
                    title: 'Tidak ada jadwal hari ini',
                    subtitle: 'Semua ruangan kosong. Tidak ada yang perlu disiapkan.',
                  )
                else
                  ...todayRooms.map((b) => MiniBookingCard(booking: b)),

                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustodianBookingsTab extends ConsumerWidget {
  const _CustodianBookingsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(myBookingsProvider);
    final bookings = state is MyBookingsSuccess
        ? state.bookings
            .where((b) => b.status.isActive && b.resource.type.name == 'room')
            .toList()
        : <BookingEntity>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Booking Ruangan Masuk')),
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
            ? const EmptyState(
                icon: Icons.meeting_room_outlined,
                title: 'Tidak ada booking masuk',
                subtitle: 'Booking ruangan yang masuk akan tampil di sini.',
              )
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