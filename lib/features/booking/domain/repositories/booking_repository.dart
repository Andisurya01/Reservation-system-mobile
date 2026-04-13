import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/booking_entity.dart';
import '../entities/rating_entity.dart';

abstract class BookingRepository {
  Future<Either<Failure, BookingEntity>> createBooking({
    required int resourceId,
    required DateTime startDate,
    required DateTime endDate,
    required String purpose,
  });

  Future<Either<Failure, List<BookingEntity>>> getMyBookings({
    int page = 1,
    int limit = 20,
  });

  Future<Either<Failure, List<BookingEntity>>> getAllBookings({
    int page = 1,
    int limit = 20,
  });

  Future<Either<Failure, BookingEntity>> getBookingById(int id);

  Future<Either<Failure, BookingEntity>> startBooking(int id);

  Future<Either<Failure, BookingEntity>> completeBooking(int id);

  Future<Either<Failure, RatingEntity>> submitRating(CreateRatingParams params);
}