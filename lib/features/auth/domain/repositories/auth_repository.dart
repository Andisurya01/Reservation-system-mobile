import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/auth_tokens_entity.dart';
import '../entities/user_entity.dart';

/// Contract — domain mendefinisikan "apa yang dibutuhkan"
/// Data layer yang implementasikan "bagaimana caranya"
abstract class AuthRepository {
  /// Login dengan email dan password
  Future<Either<Failure, LoginResultEntity>> login({
    required String email,
    required String password,
  });

  /// Refresh access token menggunakan refresh token
  Future<Either<Failure, AuthTokensEntity>> refreshToken(String refreshToken);

  /// Request OTP untuk forgot password
  Future<Either<Failure, void>> forgotPassword(String email);

  /// Verifikasi OTP — mengembalikan resetToken
  Future<Either<Failure, String>> verifyOtp({
    required String email,
    required String otpCode,
  });

  /// Reset password dengan resetToken dari verifikasi OTP
  Future<Either<Failure, void>> resetPassword({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  });

  /// Logout — clear semua token dari storage
  Future<Either<Failure, void>> logout();

  /// Get current user dari storage (untuk auto-login)
  Future<Either<Failure, UserEntity>> getCurrentUser();
}