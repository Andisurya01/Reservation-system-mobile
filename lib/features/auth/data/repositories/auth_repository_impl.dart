import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:reservation_system_mobile/core/errors/error_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/auth_tokens_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  AuthRepositoryImpl(this._remoteDataSource, this._tokenStorage);

  @override
  Future<Either<Failure, LoginResultEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _remoteDataSource.login(
        email: email,
        password: password,
      );

      // Simpan token & user ke secure storage
      await _tokenStorage.saveTokens(
        accessToken: response.data.accessToken,
        refreshToken: response.data.refreshToken,
      );
      await _tokenStorage.saveUser(response.data.user);

      return Right(LoginResultEntity(
        tokens: AuthTokensEntity(
          accessToken: response.data.accessToken,
          refreshToken: response.data.refreshToken,
          tokenType: response.data.tokenType,
          expiresIn: response.data.expiresIn,
        ),
        user: response.data.user.toEntity(),
      ));
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }

  @override
  Future<Either<Failure, AuthTokensEntity>> refreshToken(
      String refreshToken) async {
    try {
      final response = await _remoteDataSource.refreshToken(refreshToken);

      // Update access token di storage
      await _tokenStorage.saveAccessToken(response.data.accessToken);

      return Right(AuthTokensEntity(
        accessToken: response.data.accessToken,
        refreshToken: refreshToken, // refresh token tidak berubah
        tokenType: 'Bearer',
        expiresIn: response.data.expiresIn,
      ));
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }

  @override
  Future<Either<Failure, void>> forgotPassword(String email) async {
    try {
      await _remoteDataSource.forgotPassword(email);
      return const Right(null);
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }

  @override
  Future<Either<Failure, String>> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    try {
      final resetToken = await _remoteDataSource.verifyOtp(
        email: email,
        otpCode: otpCode,
      );
      return Right(resetToken);
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      await _remoteDataSource.resetPassword(
        resetToken: resetToken,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      return const Right(null);
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _tokenStorage.clearAll();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: 'Gagal logout: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    try {
      final user = await _tokenStorage.getUser();
      if (user == null) {
        return Left(const CacheFailure(message: 'Tidak ada user tersimpan'));
      }
      return Right(user.toEntity());
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }
}