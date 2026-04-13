import 'package:reservation_system_mobile/features/auth/domain/entities/user_entity.dart';

/// Token entity — hasil login yang disimpan ke secure storage
class AuthTokensEntity {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;

  const AuthTokensEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
  });
}

/// Login result entity — gabungan token + user
class LoginResultEntity {
  final AuthTokensEntity tokens;
  final UserEntity user;

  const LoginResultEntity({
    required this.tokens,
    required this.user,
  });
}