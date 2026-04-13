import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:reservation_system_mobile/features/booking/presentation/pages/resource_detail_page.dart';
import 'package:reservation_system_mobile/features/dashboard/presentation/pages/custodian_dashboard_page.dart';
import 'package:reservation_system_mobile/features/dashboard/presentation/pages/driver_dashboard_page.dart';

import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/verify_otp_page.dart';
import '../../features/auth/presentation/providers/auth_notifiers.dart';
import '../../features/auth/presentation/providers/auth_state.dart';

import '../../features/booking/presentation/pages/resource_list_page.dart';
import '../../features/booking/presentation/pages/create_booking_page.dart';
import '../../features/booking/presentation/pages/booking_detail_page.dart';
import '../../features/booking/presentation/pages/my_bookings_page.dart';
import '../../features/booking/presentation/pages/rating_page.dart';
import '../../features/booking/domain/entities/resource_entity.dart';
import '../../features/booking/domain/entities/booking_entity.dart';

import '../../features/dashboard/presentation/pages/employee_dashboard_page.dart';

abstract class AppRoutes {
  static const splash = 'splash';
  static const login = 'login';
  static const forgotPassword = 'forgot-password';
  static const verifyOtp = 'verify-otp';
  static const resetPassword = 'reset-password';
  static const adminDashboard = 'admin-dashboard';
  static const employeeDashboard = 'employee-dashboard';
  static const driverDashboard = 'driver-dashboard';
  static const custodianDashboard = 'custodian-dashboard';

  static const resources = 'resources';
  static const vehicleDetail = 'vehicle-detail';
  static const roomDetail = 'room-detail';
  static const createBooking = 'create-booking';
  static const bookingDetail = 'booking-detail';
  static const myBookings = 'my-bookings';
  static const rating = 'rating';
}

abstract class AppPaths {
  static const splash = '/';
  static const login = '/login';
  static const forgotPassword = '/forgot-password';
  static const verifyOtp = '/verify-otp';
  static const resetPassword = '/reset-password';
  static const adminDashboard = '/admin/dashboard';
  static const employeeDashboard = '/employee/dashboard';
  static const driverDashboard = '/driver/dashboard';
  static const custodianDashboard = '/custodian/dashboard';

  static const resources = '/resources';
  static const vehicleDetail = '/vehicle';
  static const roomDetail = '/room';
  static const createBooking = '/create-booking';
  static const bookingDetail = '/booking/:id';
  static const myBookings = '/my-bookings';
  static const rating = '/booking/:id/rate';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppPaths.splash,
    debugLogDiagnostics: true,
    refreshListenable: _AuthStateListenable(ref),
    redirect: (context, state) => _guard(state, ref.read(authProvider)),
    routes: _routes,
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => context.go(AppPaths.login),
          child: const Text('Kembali ke Login'),
        ),
      ),
    ),
  );
});

String? _guard(GoRouterState state, AuthState authState) {
  final loc = state.matchedLocation;
  print(loc);
  final isPublic = [
    AppPaths.login,
    AppPaths.forgotPassword,
    AppPaths.verifyOtp,
    AppPaths.resetPassword,
    AppPaths.splash,
  ].contains(loc);

  return switch (authState) {
    AuthInitial() => loc == AppPaths.splash ? null : AppPaths.splash,
    AuthLoading() => loc == AppPaths.splash ? null : AppPaths.splash,
    AuthUnauthenticated() => isPublic ? null : AppPaths.login,
    AuthSessionExpired() => AppPaths.login,
    // ✅ Fix: gunakan 'final' binding untuk akses user.role
    AuthAuthenticated(user: final user) =>
      isPublic ? _dashboardPath(user.role) : null,
  };
}

String _dashboardPath(String role) => switch (role) {
      'ADMIN' => AppPaths.adminDashboard,
      'DRIVER' => AppPaths.driverDashboard,
      'CUSTODIAN' => AppPaths.custodianDashboard,
      _ => AppPaths.employeeDashboard,
    };

final _routes = <RouteBase>[
  GoRoute(
    path: AppPaths.splash,
    name: AppRoutes.splash,
    builder: (_, __) => const SplashPage(),
  ),
  GoRoute(
    path: AppPaths.login,
    name: AppRoutes.login,
    builder: (_, __) => const LoginPage(),
  ),
  GoRoute(
    path: AppPaths.forgotPassword,
    name: AppRoutes.forgotPassword,
    builder: (_, __) => const ForgotPasswordPage(),
  ),
  GoRoute(
    path: AppPaths.verifyOtp,
    name: AppRoutes.verifyOtp,
    builder: (_, state) => VerifyOtpPage(email: state.extra as String? ?? ''),
  ),
  GoRoute(
    path: AppPaths.resetPassword,
    name: AppRoutes.resetPassword,
    builder: (_, state) =>
        ResetPasswordPage(resetToken: state.extra as String? ?? ''),
  ),
  // GoRoute(
  //   path: AppPaths.adminDashboard,
  //   name: AppRoutes.adminDashboard,
  //   builder: (_, __) => const _DashboardPlaceholder(role: 'Admin'),
  // ),
  // GoRoute(
  //   path: AppPaths.employeeDashboard,
  //   name: AppRoutes.employeeDashboard,
  //   builder: (_, __) => const _DashboardPlaceholder(role: 'Employee'),
  // ),
  // GoRoute(
  //   path: AppPaths.driverDashboard,
  //   name: AppRoutes.driverDashboard,
  //   builder: (_, __) => const _DashboardPlaceholder(role: 'Driver'),
  // ),
  // GoRoute(
  //   path: AppPaths.adminDashboard,
  //   name: AppRoutes.adminDashboard,
  //   // Admin tetap placeholder — belum ada mobile admin
  //   builder: (_, __) => const _DashboardPlaceholder(role: 'Admin'),
  // ),
  GoRoute(
    path: AppPaths.employeeDashboard,
    name: AppRoutes.employeeDashboard,
    builder: (_, __) => const EmployeeDashboardPage(),
  ),
  GoRoute(
    path: AppPaths.driverDashboard,
    name: AppRoutes.driverDashboard,
    builder: (_, __) => const DriverDashboardPage(),
  ),
  GoRoute(
    path: AppPaths.custodianDashboard,
    name: AppRoutes.custodianDashboard,
    builder: (_, __) => const CustodianDashboardPage(),
  ),
  GoRoute(
    path: AppPaths.resources,
    name: AppRoutes.resources,
    builder: (_, __) => const ResourceListPage(),
  ),
  GoRoute(
    path: AppPaths.createBooking,
    name: AppRoutes.createBooking,
    builder: (_, state) {
      final extra = state.extra as Map<String, dynamic>;
      return CreateBookingPage(
        resourceId: extra['resourceId'] as int,
        resourceName: extra['resourceName'] as String,
        resourceLocation: extra['resourceLocation'] as String?,
        resourceType: extra['resourceType'] as ResourceType,
      );
    },
  ),
  GoRoute(
    path: '/vehicle/:id',
    name: AppRoutes.vehicleDetail,
    builder: (_, state) {
      final id = int.parse(state.pathParameters['id']!);
      return ResourceDetailPage(
        resourceId: id,
        resourceType: ResourceType.vehicle,
      );
    },
  ),
  GoRoute(
    path: '/room/:id',
    name: AppRoutes.roomDetail,
    builder: (_, state) {
      final id = int.parse(state.pathParameters['id']!);
      return ResourceDetailPage(
        resourceId: id,
        resourceType: ResourceType.room,
      );
    },
  ),

  GoRoute(
    path: '/booking/:id',
    name: AppRoutes.bookingDetail,
    builder: (_, state) {
      final id = int.parse(state.pathParameters['id']!);
      return BookingDetailPage(bookingId: id);
    },
  ),
  GoRoute(
    path: AppPaths.myBookings,
    name: AppRoutes.myBookings,
    builder: (_, __) => const MyBookingsPage(),
  ),
  GoRoute(
    path: '/booking/:id/rate',
    name: AppRoutes.rating,
    builder: (_, state) {
      final booking = state.extra as BookingEntity;
      return RatingPage(booking: booking);
    },
  ),
];

class _AuthStateListenable extends ChangeNotifier {
  _AuthStateListenable(ProviderRef ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
  }
}

class _DashboardPlaceholder extends ConsumerWidget {
  final String role;
  const _DashboardPlaceholder({required this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$role Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: Center(child: Text('$role Dashboard — coming soon')),
    );
  }
}
