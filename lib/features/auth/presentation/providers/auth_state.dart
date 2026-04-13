import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';

// ─── Auth State ────────────────────────────────────────────────────────────

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final UserEntity user;
  const AuthAuthenticated(this.user);
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthSessionExpired extends AuthState {
  const AuthSessionExpired();
}

// ─── Login State ───────────────────────────────────────────────────────────

sealed class LoginState {
  const LoginState();
}

class LoginInitial extends LoginState {
  const LoginInitial();
}

class LoginLoading extends LoginState {
  const LoginLoading();
}

class LoginSuccess extends LoginState {
  final UserEntity user;
  const LoginSuccess(this.user);
}

class LoginFailure extends LoginState {
  final Failure failure;
  const LoginFailure(this.failure);
}

// ─── Forgot Password State ─────────────────────────────────────────────────

sealed class ForgotPasswordState {
  const ForgotPasswordState();
}

class ForgotPasswordInitial extends ForgotPasswordState {
  const ForgotPasswordInitial();
}

class ForgotPasswordLoading extends ForgotPasswordState {
  const ForgotPasswordLoading();
}

class ForgotPasswordSuccess extends ForgotPasswordState {
  final String email;
  const ForgotPasswordSuccess(this.email);
}

class ForgotPasswordFailure extends ForgotPasswordState {
  final Failure failure;
  const ForgotPasswordFailure(this.failure);
}

// ─── OTP State ─────────────────────────────────────────────────────────────

sealed class OtpState {
  const OtpState();
}

class OtpInitial extends OtpState {
  const OtpInitial();
}

class OtpLoading extends OtpState {
  const OtpLoading();
}

class OtpSuccess extends OtpState {
  final String resetToken;
  const OtpSuccess(this.resetToken);
}

class OtpFailure extends OtpState {
  final Failure failure;
  const OtpFailure(this.failure);
}

// ─── Reset Password State ──────────────────────────────────────────────────

sealed class ResetPasswordState {
  const ResetPasswordState();
}

class ResetPasswordInitial extends ResetPasswordState {
  const ResetPasswordInitial();
}

class ResetPasswordLoading extends ResetPasswordState {
  const ResetPasswordLoading();
}

class ResetPasswordSuccess extends ResetPasswordState {
  const ResetPasswordSuccess();
}

class ResetPasswordFailure extends ResetPasswordState {
  final Failure failure;
  const ResetPasswordFailure(this.failure);
}