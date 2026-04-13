import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/booking_entity.dart';
import '../../domain/entities/resource_entity.dart';
import '../../domain/entities/rating_entity.dart';

// ─── Resource List State ───────────────────────────────────────────────────

sealed class ResourceListState {
  const ResourceListState();
}
class ResourceListInitial extends ResourceListState { const ResourceListInitial(); }
class ResourceListLoading extends ResourceListState { const ResourceListLoading(); }
class ResourceListSuccess extends ResourceListState {
  final List<VehicleEntity> vehicles;
  final List<RoomEntity> rooms;
  final List<VehicleCategoryEntity> categories;
  const ResourceListSuccess({
    required this.vehicles,
    required this.rooms,
    required this.categories,
  });
}
class ResourceListFailure extends ResourceListState {
  final Failure failure;
  const ResourceListFailure(this.failure);
}

// ─── Resource Detail State ─────────────────────────────────────────────────

sealed class ResourceDetailState {
  const ResourceDetailState();
}
class ResourceDetailInitial extends ResourceDetailState { const ResourceDetailInitial(); }
class ResourceDetailLoading extends ResourceDetailState { const ResourceDetailLoading(); }
class ResourceDetailVehicle extends ResourceDetailState {
  final VehicleEntity vehicle;
  const ResourceDetailVehicle(this.vehicle);
}
class ResourceDetailRoom extends ResourceDetailState {
  final RoomEntity room;
  const ResourceDetailRoom(this.room);
}
class ResourceDetailFailure extends ResourceDetailState {
  final Failure failure;
  const ResourceDetailFailure(this.failure);
}

// ─── Create Booking State ──────────────────────────────────────────────────

sealed class CreateBookingState {
  const CreateBookingState();
}
class CreateBookingInitial extends CreateBookingState { const CreateBookingInitial(); }
class CreateBookingLoading extends CreateBookingState { const CreateBookingLoading(); }
class CreateBookingSuccess extends CreateBookingState {
  final BookingEntity booking;
  const CreateBookingSuccess(this.booking);
}
class CreateBookingFailure extends CreateBookingState {
  final Failure failure;
  const CreateBookingFailure(this.failure);
}

// ─── My Bookings State ─────────────────────────────────────────────────────

sealed class MyBookingsState {
  const MyBookingsState();
}
class MyBookingsInitial extends MyBookingsState { const MyBookingsInitial(); }
class MyBookingsLoading extends MyBookingsState { const MyBookingsLoading(); }
class MyBookingsSuccess extends MyBookingsState {
  final List<BookingEntity> bookings;
  const MyBookingsSuccess(this.bookings);
}
class MyBookingsFailure extends MyBookingsState {
  final Failure failure;
  const MyBookingsFailure(this.failure);
}

// ─── Booking Detail State ──────────────────────────────────────────────────

sealed class BookingDetailState {
  const BookingDetailState();
}
class BookingDetailInitial extends BookingDetailState { const BookingDetailInitial(); }
class BookingDetailLoading extends BookingDetailState { const BookingDetailLoading(); }
class BookingDetailSuccess extends BookingDetailState {
  final BookingEntity booking;
  const BookingDetailSuccess(this.booking);
}
class BookingDetailFailure extends BookingDetailState {
  final Failure failure;
  const BookingDetailFailure(this.failure);
}

// ─── Booking Action State (start/complete) ─────────────────────────────────

sealed class BookingActionState {
  const BookingActionState();
}
class BookingActionIdle extends BookingActionState { const BookingActionIdle(); }
class BookingActionLoading extends BookingActionState { const BookingActionLoading(); }
class BookingActionSuccess extends BookingActionState {
  final BookingEntity booking;
  const BookingActionSuccess(this.booking);
}
class BookingActionFailure extends BookingActionState {
  final Failure failure;
  const BookingActionFailure(this.failure);
}

// ─── Rating State ──────────────────────────────────────────────────────────

sealed class RatingState {
  const RatingState();
}
class RatingInitial extends RatingState { const RatingInitial(); }
class RatingLoading extends RatingState { const RatingLoading(); }
class RatingSuccess extends RatingState { const RatingSuccess(); }
class RatingFailure extends RatingState {
  final Failure failure;
  const RatingFailure(this.failure);
}