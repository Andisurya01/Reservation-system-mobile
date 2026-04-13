import '../../domain/entities/auth_tokens_entity.dart';
import '../../domain/entities/user_entity.dart';

// ─── User Model ────────────────────────────────────────────────────────────
// Karena kita tidak bisa run build_runner sekarang,
// kita tulis manual tapi tetap dengan pattern yang sama

class UserModel {
  final int id;
  final String employeeId;
  final String name;
  final String email;
  final String role;
  final String department;
  final String? profilePhoto;
  final bool isActive;

  const UserModel({
    required this.id,
    required this.employeeId,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
    this.profilePhoto,
    this.isActive = true,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as int,
    employeeId: json['employeeId'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    role: json['role'] as String,
    department: json['department'] as String,
    profilePhoto: json['profilePhoto'] as String?,
    isActive: json['isActive'] as bool? ?? true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'employeeId': employeeId,
    'name': name,
    'email': email,
    'role': role,
    'department': department,
    'profilePhoto': profilePhoto,
    'isActive': isActive,
  };

  /// Convert ke Entity — satu-satunya cara domain layer kenal user
  UserEntity toEntity() => UserEntity(
    id: id,
    employeeId: employeeId,
    name: name,
    email: email,
    role: role,
    department: department,
    profilePhoto: profilePhoto,
    isActive: isActive,
  );
}

// ─── Auth Tokens Model ─────────────────────────────────────────────────────

class AuthTokensModel {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;

  const AuthTokensModel({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
  });

  factory AuthTokensModel.fromJson(Map<String, dynamic> json) => AuthTokensModel(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
    tokenType: json['tokenType'] as String? ?? 'Bearer',
    expiresIn: json['expiresIn'] as int? ?? 900,
  );

  AuthTokensEntity toEntity() => AuthTokensEntity(
    accessToken: accessToken,
    refreshToken: refreshToken,
    tokenType: tokenType,
    expiresIn: expiresIn,
  );
}

// ─── Login Response Model ──────────────────────────────────────────────────

class LoginResponseModel {
  final bool success;
  final String message;
  final LoginDataModel data;

  const LoginResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      LoginResponseModel(
        success: json['success'] as bool,
        message: json['message'] as String,
        data: LoginDataModel.fromJson(json['data'] as Map<String, dynamic>),
      );
}

class LoginDataModel {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;
  final UserModel user;

  const LoginDataModel({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
    required this.user,
  });

  factory LoginDataModel.fromJson(Map<String, dynamic> json) => LoginDataModel(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
    tokenType: json['tokenType'] as String? ?? 'Bearer',
    expiresIn: json['expiresIn'] as int? ?? 900,
    user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
  );
}

// ─── Refresh Token Response Model ─────────────────────────────────────────

class RefreshTokenResponseModel {
  final bool success;
  final String message;
  final RefreshTokenDataModel data;

  const RefreshTokenResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory RefreshTokenResponseModel.fromJson(Map<String, dynamic> json) =>
      RefreshTokenResponseModel(
        success: json['success'] as bool,
        message: json['message'] as String,
        data: RefreshTokenDataModel.fromJson(json['data'] as Map<String, dynamic>),
      );
}

class RefreshTokenDataModel {
  final String accessToken;
  final int expiresIn;

  const RefreshTokenDataModel({
    required this.accessToken,
    required this.expiresIn,
  });

  factory RefreshTokenDataModel.fromJson(Map<String, dynamic> json) =>
      RefreshTokenDataModel(
        accessToken: json['accessToken'] as String,
        expiresIn: json['expiresIn'] as int? ?? 900,
      );
}