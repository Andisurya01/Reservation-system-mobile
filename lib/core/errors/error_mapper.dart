import 'package:dio/dio.dart';
import 'exceptions.dart';
import 'failures.dart';

abstract class ErrorMapper {
  static Failure map(Object error) {
    if (error is DioException)        return _fromDio(error);
    if (error is ServerException)     return ServerFailure(message: error.message, statusCode: error.statusCode);
    if (error is NetworkException)    return const NetworkFailure();
    if (error is UnauthorizedException) return const UnauthorizedFailure();
    if (error is CacheException)      return CacheFailure(message: error.message);
    if (error is OtpException)        return OtpFailure(message: error.message);
    return UnknownFailure(message: error.toString());
  }

  static Failure _fromDio(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout =>
        const NetworkFailure(),

      DioExceptionType.receiveTimeout =>
        const ServerFailure(message: 'Server tidak merespons. Coba lagi.'),

      DioExceptionType.badResponse =>
        _fromStatusCode(e.response?.statusCode, e.response?.data),

      _ => const UnknownFailure(),
    };
  }

  static Failure _fromStatusCode(int? code, dynamic data) {
    final message = _extractMessage(data);
    return switch (code) {
      400 => ServerFailure(message: message, statusCode: 400),
      401 => UnauthorizedFailure(message: message),
      403 => const ServerFailure(message: 'Akses ditolak.', statusCode: 403),
      404 => const NotFoundFailure(),
      422 => ServerFailure(message: message, statusCode: 422),
      429 => const ServerFailure(
          message: 'Terlalu banyak percobaan. Tunggu beberapa saat.',
          statusCode: 429,
        ),
      500 => const ServerFailure(
          message: 'Server sedang bermasalah. Coba beberapa saat lagi.',
          statusCode: 500,
        ),
      _ => UnknownFailure(message: message),
    };
  }

  static String _extractMessage(dynamic data) {
    if (data == null) return 'Terjadi kesalahan.';
    if (data is Map<String, dynamic>) {
      final msg = data['message'];
      if (msg is String && msg.isNotEmpty) return msg;
      final detail = data['detail'];
      if (detail is String && detail.isNotEmpty) return detail;
    }
    return 'Terjadi kesalahan.';
  }
}