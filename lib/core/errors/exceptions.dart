// Exception hanya dipakai di data layer
// Tidak boleh keluar ke domain atau presentation

class ServerException implements Exception {
  final String message;
  final int statusCode;
  const ServerException({required this.message, required this.statusCode});
}

class NetworkException implements Exception {
  const NetworkException();
}

class UnauthorizedException implements Exception {
  const UnauthorizedException();
}

class CacheException implements Exception {
  final String message;
  const CacheException({required this.message});
}

class OtpException implements Exception {
  final String message;
  const OtpException({required this.message});
}