import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/auth_tokens_entity.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

// ─── Login Use Case ────────────────────────────────────────────────────────

class LoginParams {
  final String email;
  final String password;
  const LoginParams({required this.email, required this.password});
}

@lazySingleton
class LoginUseCase {
  final AuthRepository _repository;
  LoginUseCase(this._repository);

  Future<Either<Failure, LoginResultEntity>> execute(LoginParams params) async {
    // Validasi basic di use case — bukan di UI
    if (params.email.trim().isEmpty) {
      return Left(ValidationFailure(message: 'Email tidak boleh kosong'));
    }
    if (params.password.isEmpty) {
      return Left(ValidationFailure(message: 'Password tidak boleh kosong'));
    }
    return _repository.login(
      email: params.email.trim(),
      password: params.password,
    );
  }
}

// ─── Refresh Token Use Case ────────────────────────────────────────────────

@lazySingleton
class RefreshTokenUseCase {
  final AuthRepository _repository;
  RefreshTokenUseCase(this._repository);

  Future<Either<Failure, AuthTokensEntity>> execute(String refreshToken) =>
      _repository.refreshToken(refreshToken);
}

// ─── Forgot Password Use Case ──────────────────────────────────────────────

@lazySingleton
class ForgotPasswordUseCase {
  final AuthRepository _repository;
  ForgotPasswordUseCase(this._repository);

  Future<Either<Failure, void>> execute(String email) async {
    if (email.trim().isEmpty) {
      return Left(ValidationFailure(message: 'Email tidak boleh kosong'));
    }
    if (!_isValidEmail(email.trim())) {
      return Left(ValidationFailure(message: 'Format email tidak valid'));
    }
    return _repository.forgotPassword(email.trim());
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email);
  }
}

// ─── Verify OTP Use Case ───────────────────────────────────────────────────

class VerifyOtpParams {
  final String email;
  final String otpCode;
  const VerifyOtpParams({required this.email, required this.otpCode});
}

@lazySingleton
class VerifyOtpUseCase {
  final AuthRepository _repository;
  VerifyOtpUseCase(this._repository);

  Future<Either<Failure, String>> execute(VerifyOtpParams params) async {
    if (params.otpCode.length != 6) {
      return Left(ValidationFailure(message: 'Kode OTP harus 6 digit'));
    }
    return _repository.verifyOtp(
      email: params.email,
      otpCode: params.otpCode,
    );
  }
}

// ─── Reset Password Use Case ───────────────────────────────────────────────

class ResetPasswordParams {
  final String resetToken;
  final String newPassword;
  final String confirmPassword;
  const ResetPasswordParams({
    required this.resetToken,
    required this.newPassword,
    required this.confirmPassword,
  });
}

@lazySingleton
class ResetPasswordUseCase {
  final AuthRepository _repository;
  ResetPasswordUseCase(this._repository);

  Future<Either<Failure, void>> execute(ResetPasswordParams params) async {
    if (params.newPassword.isEmpty) {
      return Left(ValidationFailure(message: 'Password baru tidak boleh kosong'));
    }
    if (params.newPassword.length < 8) {
      return Left(ValidationFailure(message: 'Password minimal 8 karakter'));
    }
    if (!_hasUppercase(params.newPassword)) {
      return Left(ValidationFailure(message: 'Password harus mengandung huruf kapital'));
    }
    if (!_hasNumberOrSymbol(params.newPassword)) {
      return Left(ValidationFailure(message: 'Password harus mengandung angka atau simbol'));
    }
    if (params.newPassword != params.confirmPassword) {
      return Left(ValidationFailure(message: 'Konfirmasi password tidak cocok'));
    }
    return _repository.resetPassword(
      resetToken: params.resetToken,
      newPassword: params.newPassword,
      confirmPassword: params.confirmPassword,
    );
  }

  bool _hasUppercase(String password) =>
      password.contains(RegExp(r'[A-Z]'));

  bool _hasNumberOrSymbol(String password) =>
      password.contains(RegExp(r'[0-9!@#$%^&*(),.?":{}|<>]'));
}

// ─── Logout Use Case ───────────────────────────────────────────────────────

@lazySingleton
class LogoutUseCase {
  final AuthRepository _repository;
  LogoutUseCase(this._repository);

  Future<Either<Failure, void>> execute() => _repository.logout();
}

// ─── Get Current User Use Case ─────────────────────────────────────────────

@lazySingleton
class GetCurrentUserUseCase {
  final AuthRepository _repository;
  GetCurrentUserUseCase(this._repository);

  Future<Either<Failure, UserEntity>> execute() =>
      _repository.getCurrentUser();
}