/// User entity — pure Dart, zero package dependency
/// Representasi bisnis dari user, bukan model API
class UserEntity {
  final int id;
  final String employeeId;
  final String name;
  final String email;
  final String role;
  final String department;
  final String? profilePhoto;
  final bool isActive;

  const UserEntity({
    required this.id,
    required this.employeeId,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
    this.profilePhoto,
    this.isActive = true,
  });

  bool get isAdmin => role == 'ADMIN';
  bool get isEmployee => role == 'EMPLOYEE';
  bool get isDriver => role == 'DRIVER';

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, 2).toUpperCase();
  }
}