import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'auth_state.dart';

// ─── Auth Notifier ─────────────────────────────────────────────────────────
// Global auth state — satu instance, diwatch router dan seluruh app

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthInitial()) {
    _checkInitialAuth();
  }

  /// Dipanggil saat app start — cek apakah ada token tersimpan
  Future<void> _checkInitialAuth() async {
    state = const AuthLoading();
    final result = await sl<GetCurrentUserUseCase>().execute();
    state = result.fold(
      (_) => const AuthUnauthenticated(),
      (user) => AuthAuthenticated(user),
    );
  }

  /// Dipanggil dari LoginNotifier setelah login sukses
  void setAuthenticated(UserEntity user) {
    state = AuthAuthenticated(user);
  }

  /// Dipanggil dari logout button / token refresh gagal
  Future<void> logout() async {
    await sl<LogoutUseCase>().execute();
    state = const AuthUnauthenticated();
  }

  /// Dipanggil dari TokenRefreshInterceptor saat refresh gagal
  void setSessionExpired() {
    state = const AuthSessionExpired();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (_) => AuthNotifier(),
);

// ─── Login Notifier ────────────────────────────────────────────────────────

class LoginNotifier extends StateNotifier<LoginState> {
  LoginNotifier() : super(const LoginInitial());

  Future<void> login({
    required String email,
    required String password,
    required AuthNotifier authNotifier,
  }) async {
    state = const LoginLoading();

    final result = await sl<LoginUseCase>().execute(
      LoginParams(email: email, password: password),
    );

    state = result.fold(
      (failure) => LoginFailure(failure),
      (loginResult) {
        // Update global auth state — trigger GoRouter redirect
        authNotifier.setAuthenticated(loginResult.user);
        return LoginSuccess(loginResult.user);
      },
    );
  }

  void reset() => state = const LoginInitial();
}

final loginProvider = StateNotifierProvider<LoginNotifier, LoginState>(
  (_) => LoginNotifier(),
);

// ─── Forgot Password Notifier ──────────────────────────────────────────────

class ForgotPasswordNotifier extends StateNotifier<ForgotPasswordState> {
  ForgotPasswordNotifier() : super(const ForgotPasswordInitial());

  Future<void> sendOtp(String email) async {
    state = const ForgotPasswordLoading();

    final result = await sl<ForgotPasswordUseCase>().execute(email);

    state = result.fold(
      (failure) => ForgotPasswordFailure(failure),
      (_) => ForgotPasswordSuccess(email),
    );
  }

  void reset() => state = const ForgotPasswordInitial();
}

final forgotPasswordProvider =
    StateNotifierProvider<ForgotPasswordNotifier, ForgotPasswordState>(
  (_) => ForgotPasswordNotifier(),
);

// ─── OTP Notifier ──────────────────────────────────────────────────────────

class OtpNotifier extends StateNotifier<OtpState> {
  OtpNotifier() : super(const OtpInitial());

  Future<void> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    state = const OtpLoading();

    final result = await sl<VerifyOtpUseCase>().execute(
      VerifyOtpParams(email: email, otpCode: otpCode),
    );

    state = result.fold(
      (failure) => OtpFailure(failure),
      (resetToken) => OtpSuccess(resetToken),
    );
  }

  void reset() => state = const OtpInitial();
}

final otpProvider = StateNotifierProvider<OtpNotifier, OtpState>(
  (_) => OtpNotifier(),
);

// ─── Reset Password Notifier ───────────────────────────────────────────────

class ResetPasswordNotifier extends StateNotifier<ResetPasswordState> {
  ResetPasswordNotifier() : super(const ResetPasswordInitial());

  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    state = const ResetPasswordLoading();

    final result = await sl<ResetPasswordUseCase>().execute(
      ResetPasswordParams(
        resetToken: resetToken,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      ),
    );

    state = result.fold(
      (failure) => ResetPasswordFailure(failure),
      (_) => const ResetPasswordSuccess(),
    );
  }

  void reset() => state = const ResetPasswordInitial();
}

final resetPasswordProvider =
    StateNotifierProvider<ResetPasswordNotifier, ResetPasswordState>(
  (_) => ResetPasswordNotifier(),
);