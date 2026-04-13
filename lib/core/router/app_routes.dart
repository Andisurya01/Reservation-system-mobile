// app_routes.dart — jadikan ini file definitif

abstract class AppRoutes {
  static const splash = 'splash';
  static const login = 'login';
  static const forgotPassword = 'forgot-password';
  static const verifyOtp = 'verify-otp';
  static const resetPassword = 'reset-password';
  static const adminDashboard = 'admin-dashboard';
  static const employeeDashboard = 'employee-dashboard';
  static const driverDashboard = 'driver-dashboard';

  static const resources = 'resources';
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
  static const resources = '/resources';
  static const createBooking = '/create-booking';
  static const bookingDetail = '/booking/:id';
  static const myBookings = '/my-bookings';
  static const rating = '/booking/:id/rate';
}
