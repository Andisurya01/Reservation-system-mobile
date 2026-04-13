class RatingEntity {
  final int id;
  final int bookingId;
  final int driverId;
  final int ratedById;
  final int rating; // 1-5
  final String? review;
  final DateTime createdAt;

  const RatingEntity({
    required this.id,
    required this.bookingId,
    required this.driverId,
    required this.ratedById,
    required this.rating,
    this.review,
    required this.createdAt,
  });
}

class CreateRatingParams {
  final int bookingId;
  final int rating;
  final String? review;

  const CreateRatingParams({
    required this.bookingId,
    required this.rating,
    this.review,
  });
}