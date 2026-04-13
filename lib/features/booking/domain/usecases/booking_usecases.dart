import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/booking_entity.dart';
import '../entities/rating_entity.dart';
import '../repositories/booking_repository.dart';

class CreateBookingParams {
  final int resourceId;
  final DateTime startDate;
  final DateTime endDate;
  final String purpose;

  const CreateBookingParams({
    required this.resourceId,
    required this.startDate,
    required this.endDate,
    required this.purpose,
  });
}

class CreateBookingUseCase {
  final BookingRepository _repository;
  CreateBookingUseCase(this._repository);

  Future<Either<Failure, BookingEntity>> execute(
    CreateBookingParams params,
  ) async {
    if (params.purpose.trim().isEmpty) {
      return Left(ValidationFailure(message: 'Tujuan booking tidak boleh kosong'));
    }
    if (params.endDate.isBefore(params.startDate)) {
      return Left(ValidationFailure(message: 'Tanggal selesai tidak boleh sebelum tanggal mulai'));
    }
    return _repository.createBooking(
      resourceId: params.resourceId,
      startDate: params.startDate,
      endDate: params.endDate,
      purpose: params.purpose.trim(),
    );
  }
}

class GetMyBookingsUseCase {
  final BookingRepository _repository;
  GetMyBookingsUseCase(this._repository);

  Future<Either<Failure, List<BookingEntity>>> execute({
    int page = 1,
    int limit = 20,
  }) =>
      _repository.getMyBookings(page: page, limit: limit);
}

class GetAllBookingsUseCase {
  final BookingRepository _repository;
  GetAllBookingsUseCase(this._repository);

  Future<Either<Failure, List<BookingEntity>>> execute({
    int page = 1,
    int limit = 20,
  }) =>
      _repository.getAllBookings(page: page, limit: limit);
}

class GetBookingByIdUseCase {
  final BookingRepository _repository;
  GetBookingByIdUseCase(this._repository);

  Future<Either<Failure, BookingEntity>> execute(int id) =>
      _repository.getBookingById(id);
}

class StartBookingUseCase {
  final BookingRepository _repository;
  StartBookingUseCase(this._repository);

  Future<Either<Failure, BookingEntity>> execute(int id) =>
      _repository.startBooking(id);
}

class CompleteBookingUseCase {
  final BookingRepository _repository;
  CompleteBookingUseCase(this._repository);

  Future<Either<Failure, BookingEntity>> execute(int id) =>
      _repository.completeBooking(id);
}

class SubmitRatingUseCase {
  final BookingRepository _repository;
  SubmitRatingUseCase(this._repository);

  Future<Either<Failure, RatingEntity>> execute(
    CreateRatingParams params,
  ) async {
    if (params.rating < 1 || params.rating > 5) {
      return Left(ValidationFailure(message: 'Rating harus antara 1 dan 5'));
    }
    return _repository.submitRating(params);
  }
}