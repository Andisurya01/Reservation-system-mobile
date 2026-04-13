abstract class Failure {
  final String message;
  final int? statusCode;
  const Failure({required this.message, this.statusCode});
}

class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.statusCode});
}

class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'Tidak ada koneksi internet.',
  });
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    super.message = 'Sesi kamu telah berakhir. Silakan login kembali.',
  });
}

class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message = 'Data tidak ditemukan.'});
}

class ValidationFailure extends Failure {
  const ValidationFailure({required super.message});
}

class CacheFailure extends Failure {
  const CacheFailure({required super.message});
}

class OtpFailure extends Failure {
  const OtpFailure({required super.message});
}

class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'Terjadi kesalahan yang tidak diketahui.',
  });
}