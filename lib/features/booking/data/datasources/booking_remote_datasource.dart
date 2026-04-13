import 'package:dio/dio.dart';
import '../models/booking_model.dart';

abstract class BookingRemoteDataSource {
  Future<BookingModel> createBooking({
    required int resourceId,
    required DateTime startDate,
    required DateTime endDate,
    required String purpose,
  });

  Future<List<BookingModel>> getMyBookings({int page, int limit});
  Future<List<BookingModel>> getAllBookings({int page, int limit});
  Future<BookingModel> getBookingById(int id);
  Future<BookingModel> startBooking(int id);
  Future<BookingModel> completeBooking(int id);
  Future<RatingModel> submitRating({
    required int bookingId,
    required int rating,
    String? review,
  });
}

class BookingRemoteDataSourceImpl implements BookingRemoteDataSource {
  final Dio _dio;
  const BookingRemoteDataSourceImpl(this._dio);

  @override
  Future<BookingModel> createBooking({
    required int resourceId,
    required DateTime startDate,
    required DateTime endDate,
    required String purpose,
  }) async {
    final response = await _dio.post(
      '/bookings',
      data: {
        'resourceId': resourceId,
        'startDate':  startDate.toIso8601String(),
        'endDate':    endDate.toIso8601String(),
        'purpose':    purpose,
      },
    );
    return BookingModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<BookingModel>> getMyBookings({
    int page = 1,
    int limit = 20,
  }) async {
    // Menggunakan endpoint /bookings dengan filter user dari token
    final response = await _dio.get(
      '/bookings',
      queryParameters: {'page': page, 'limit': limit},
    );
    final data = response.data['data'] as List;
    return data.map((e) => BookingModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<BookingModel>> getAllBookings({
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _dio.get(
      '/bookings',
      queryParameters: {'page': page, 'limit': limit},
    );
    final data = response.data['data'] as List;
    return data.map((e) => BookingModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<BookingModel> getBookingById(int id) async {
    final response = await _dio.get('/bookings/$id');
    return BookingModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<BookingModel> startBooking(int id) async {
    final response = await _dio.patch('/bookings/$id/start');
    return BookingModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<BookingModel> completeBooking(int id) async {
    final response = await _dio.patch('/bookings/$id/complete');
    return BookingModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<RatingModel> submitRating({
    required int bookingId,
    required int rating,
    String? review,
  }) async {
    final response = await _dio.post(
      '/bookings/$bookingId/rating',
      data: {
        'rating': rating,
        if (review != null) 'review': review,
      },
    );
    return RatingModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }
}