import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_constants.dart';
import '../../features/auth/data/models/auth_models.dart';

class TokenStorage {
  final FlutterSecureStorage _storage;
  const TokenStorage(this._storage);

  // Access Token
  Future<String?> getAccessToken() =>
      _storage.read(key: AppConstants.keyAccessToken);

  Future<void> saveAccessToken(String token) =>
      _storage.write(key: AppConstants.keyAccessToken, value: token);

  // Refresh Token
  Future<String?> getRefreshToken() =>
      _storage.read(key: AppConstants.keyRefreshToken);

  // Save keduanya sekaligus
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: AppConstants.keyAccessToken, value: accessToken),
      _storage.write(key: AppConstants.keyRefreshToken, value: refreshToken),
    ]);
  }

  // User
  Future<void> saveUser(UserModel user) => _storage.write(
        key: AppConstants.keyCurrentUser,
        value: jsonEncode(user.toJson()),
      );

  Future<UserModel?> getUser() async {
    try {
      final raw = await _storage.read(key: AppConstants.keyCurrentUser);
      if (raw == null) return null;
      return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      await _storage.delete(key: AppConstants.keyCurrentUser);
      return null;
    }
  }

  Future<bool> hasValidSession() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearAll() => Future.wait([
        _storage.delete(key: AppConstants.keyAccessToken),
        _storage.delete(key: AppConstants.keyRefreshToken),
        _storage.delete(key: AppConstants.keyCurrentUser),
      ]);
}