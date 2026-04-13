import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/booking_entity.dart';
import '../../domain/entities/rating_entity.dart';
import '../../domain/repositories/booking_repository.dart';
import '../datasources/booking_remote_datasource.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDataSource _dataSource;
  const BookingRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, BookingEntity>> createBooking({
    required int resourceId,
    required DateTime startDate,
    required DateTime endDate,
    required String purpose,
  }) async {
    try {
      final model = await _dataSource.createBooking(
        resourceId: resourceId,
        startDate:  startDate,
        endDate:    endDate,
        purpose:    purpose,
      );
      return Right(model.toEntity());
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }

  @override
  Future<Either<Failure, List<BookingEntity>>> getMyBookings({
    int page = 1, int limit = 20,
  }) async {
    try {
      final models = await _dataSource.getMyBookings(page: page, limit: limit);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }

  @override
  Future<Either<Failure, List<BookingEntity>>> getAllBookings({
    int page = 1, int limit = 20,
  }) async {
    try {
      final models = await _dataSource.getAllBookings(page: page, limit: limit);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }

  @override
  Future<Either<Failure, BookingEntity>> getBookingById(int id) async {
    try {
      final model = await _dataSource.getBookingById(id);
      return Right(model.toEntity());
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }

  @override
  Future<Either<Failure, BookingEntity>> startBooking(int id) async {
    try {
      final model = await _dataSource.startBooking(id);
      return Right(model.toEntity());
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }

  @override
  Future<Either<Failure, BookingEntity>> completeBooking(int id) async {
    try {
      final model = await _dataSource.completeBooking(id);
      return Right(model.toEntity());
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }

  @override
  Future<Either<Failure, RatingEntity>> submitRating(
    CreateRatingParams params,
  ) async {
    try {
      final model = await _dataSource.submitRating(
        bookingId: params.bookingId,
        rating:    params.rating,
        review:    params.review,
      );
      return Right(RatingEntity(
        id:        model.id,
        bookingId: model.bookingId,
        driverId:  model.driverId,
        ratedById: model.ratedById,
        rating:    model.rating,
        review:    model.review,
        createdAt: model.createdAt,
      ));
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }
}