abstract class AppConstants {
  // Endpoints
  static const endpointLogin = '/auth/login';
  static const endpointRefresh = '/auth/refresh';
  static const endpointForgotPassword = '/auth/forgot-password';
  static const endpointVerifyOtp = '/auth/verify-otp';
  static const endpointResetPassword = '/auth/reset-password';

  // Booking endpoints
  static const endpointBookings = '/bookings';
  static const endpointBookingsMy = '/bookings/my';
  static const endpointVehicles = '/vehicles';
  static const endpointVehicleCategories = '/vehicles/categories';
  static const endpointRooms = '/rooms';

  // Storage Keys
  static const keyAccessToken = 'access_token';
  static const keyRefreshToken = 'refresh_token';
  static const keyCurrentUser = 'current_user';

  // Roles
  static const roleAdmin = 'ADMIN';
  static const roleEmployee = 'EMPLOYEE';
  static const roleDriver = 'DRIVER';
  static const roleCustodian = 'CUSTODIAN';

  // Validation
  static const minPasswordLength = 8;
  static const otpLength = 6;
  static const otpResendSeconds = 59;
}
