import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:reservation_system_mobile/core/widgets/app_bottom_nav.dart';
import 'package:reservation_system_mobile/features/dashboard/presentation/widgets/widgets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../features/auth/presentation/providers/auth_notifiers.dart';
import '../../../../features/auth/presentation/providers/auth_state.dart';
import '../../../../features/booking/presentation/providers/booking_notifiers.dart';
import '../../../../features/booking/presentation/providers/booking_state.dart';
import '../../../../features/booking/presentation/widgets/booking_widgets.dart';
import '../../../../features/booking/domain/entities/booking_entity.dart';

class EmployeeDashboardPage extends ConsumerStatefulWidget {
  const EmployeeDashboardPage({super.key});

  @override
  ConsumerState<EmployeeDashboardPage> createState() =>
      _EmployeeDashboardPageState();
}

class _EmployeeDashboardPageState
    extends ConsumerState<EmployeeDashboardPage> {
  int _selectedIndex = 0;

  static const _pages = [
    _HomeTab(),
    _BookingTab(),
    _MyBookingsTab(),
    _ProfileTab(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(myBookingsProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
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

// ─── Home Tab ──────────────────────────────────────────────────────────────

class _HomeTab extends ConsumerWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState     = ref.watch(authProvider);
    final bookingState  = ref.watch(myBookingsProvider);
    final userName      = authState is AuthAuthenticated
        ? authState.user.name.split(' ').first
        : 'User';

    final now     = DateTime.now();
    final hour    = now.hour;
    final greeting = hour < 12 ? 'Selamat Pagi' :
                     hour < 17 ? 'Selamat Siang' : 'Selamat Malam';

    // Active bookings for quick stats
    final activeBookings = bookingState is MyBookingsSuccess
        ? bookingState.bookings.where((b) => b.status.isActive).toList()
        : <BookingEntity>[];

    final ongoingBooking = activeBookings
        .where((b) => b.status == BookingStatus.ongoing)
        .firstOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Header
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
                    colors: [AppColors.primary, Color(0xFF1D4ED8)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$greeting, $userName 👋',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('EEEE, d MMMM yyyy').format(now),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: Colors.white.withOpacity(0.2),
                              child: Text(
                                authState is AuthAuthenticated
                                    ? authState.user.initials
                                    : 'U',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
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

                // Stats row
                Row(
                  children: [
                    StatCard(
                      icon: Icons.pending_outlined,
                      label: 'Pending',
                      value: '${activeBookings.where((b) => b.status == BookingStatus.pending).length}',
                      color: const Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 12),
                    StatCard(
                      icon: Icons.check_circle_outline,
                      label: 'Approved',
                      value: '${activeBookings.where((b) => b.status == BookingStatus.approved).length}',
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    StatCard(
                      icon: Icons.play_circle_outline,
                      label: 'Ongoing',
                      value: '${activeBookings.where((b) => b.status == BookingStatus.ongoing).length}',
                      color: AppColors.success,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Ongoing booking highlight
                if (ongoingBooking != null) ...[
                  const SectionHeader(title: 'Sedang Berlangsung'),
                  const SizedBox(height: 10),
                  OngoingCard(booking: ongoingBooking),
                  const SizedBox(height: 20),
                ],

                // Quick actions
                const SectionHeader(title: 'Quick Actions'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    QuickAction(
                      icon: Icons.add_circle_outline,
                      label: 'Booking Baru',
                      color: AppColors.primary,
                      onTap: () => context.push(AppPaths.resources),
                    ),
                    const SizedBox(width: 12),
                    QuickAction(
                      icon: Icons.directions_car_outlined,
                      label: 'Kendaraan',
                      color: const Color(0xFF0EA5E9),
                      onTap: () => context.push(AppPaths.resources),
                    ),
                    const SizedBox(width: 12),
                    QuickAction(
                      icon: Icons.meeting_room_outlined,
                      label: 'Ruangan',
                      color: const Color(0xFF8B5CF6),
                      onTap: () => context.push(AppPaths.resources),
                    ),
                    const SizedBox(width: 12),
                    QuickAction(
                      icon: Icons.history,
                      label: 'Riwayat',
                      color: const Color(0xFFF59E0B),
                      onTap: () => context.push(AppPaths.myBookings),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Active bookings list
                SectionHeader(
                  title: 'Booking Aktif',
                  actionLabel: activeBookings.isEmpty ? null : 'Lihat Semua',
                  onAction: () => context.push(AppPaths.myBookings),
                ),
                const SizedBox(height: 12),

                if (bookingState is MyBookingsLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (activeBookings.isEmpty)
                  EmptyActiveBookings(
                    onNewBooking: () => context.push(AppPaths.resources),
                  )
                else
                  ...activeBookings.take(3).map((b) => MiniBookingCard(booking: b)),

                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Booking Tab ───────────────────────────────────────────────────────────

class _BookingTab extends StatelessWidget {
  const _BookingTab();

  @override
  Widget build(BuildContext context) {
    // Redirect ke resource list page
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Booking')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.add_circle_outline,
                  size: 32, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            const Text('Buat Booking Baru', style: AppTextStyles.headingMedium),
            const SizedBox(height: 8),
            const Text(
              'Pilih kendaraan atau ruangan\nyang ingin kamu pinjam',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.push(AppPaths.resources),
              icon: const Icon(Icons.search, size: 18),
              label: const Text('Cari Resource'),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── My Bookings Tab ───────────────────────────────────────────────────────

class _MyBookingsTab extends ConsumerWidget {
  const _MyBookingsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Re-use MyBookingsPage langsung
    // Tapi karena inside IndexedStack, navigasi internal ditangani router
    return Navigator(
      onGenerateRoute: (_) => MaterialPageRoute(
        builder: (_) => const _MyBookingsTabContent(),
      ),
    );
  }
}

class _MyBookingsTabContent extends ConsumerStatefulWidget {
  const _MyBookingsTabContent({super.key});

  @override
  ConsumerState<_MyBookingsTabContent> createState() =>
      _MyBookingsTabContentState();
}

class _MyBookingsTabContentState
    extends ConsumerState<_MyBookingsTabContent>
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
        onPressed: () => context.push(AppPaths.resources),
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
              _BookingListSection(
                bookings: bookings.where((b) => b.status.isActive).toList(),
                emptyTitle: 'Belum ada booking aktif',
                emptySubtitle: 'Tekan + untuk buat booking baru.',
              ),
              _BookingListSection(
                bookings: bookings.where((b) => b.status.isFinished).toList(),
                emptyTitle: 'Belum ada riwayat',
                emptySubtitle: 'Riwayat akan muncul di sini.',
              ),
            ],
          ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _BookingListSection extends StatelessWidget {
  final List<BookingEntity> bookings;
  final String emptyTitle;
  final String emptySubtitle;

  const _BookingListSection({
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
      itemBuilder: (_, i) => MiniBookingCard(booking: bookings[i], showFull: true),
    );
  }
}

// ─── Profile Tab ───────────────────────────────────────────────────────────

class _ProfileTab extends ConsumerWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState is AuthAuthenticated ? authState.user : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        children: [
          // Avatar header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.primaryLight,
                  child: Text(
                    user?.initials ?? 'U',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(user?.name ?? '-', style: AppTextStyles.headingLarge),
                const SizedBox(height: 4),
                Text(user?.email ?? '-', style: AppTextStyles.bodyMedium),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    user?.role ?? '-',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Info section
          ProfileSection(
            title: 'Informasi Akun',
            children: [
              ProfileTile(
                icon: Icons.badge_outlined,
                label: 'Employee ID',
                value: user?.employeeId ?? '-',
              ),
              ProfileTile(
                icon: Icons.business_outlined,
                label: 'Departemen',
                value: user?.department ?? '-',
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Actions
          ProfileSection(
            title: 'Lainnya',
            children: [
              ProfileTile(
                icon: Icons.lock_outline,
                label: 'Ubah Password',
                onTap: () {},
              ),
              ProfileTile(
                icon: Icons.notifications_outlined,
                label: 'Notifikasi',
                onTap: () {},
              ),
              ProfileTile(
                icon: Icons.help_outline,
                label: 'Bantuan',
                onTap: () {},
              ),
              ProfileTile(
                icon: Icons.logout,
                label: 'Logout',
                isDestructive: true,
                onTap: () => _confirmLogout(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah kamu yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authProvider.notifier).logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}