import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reservation_system_mobile/core/errors/failures.dart';
import 'package:reservation_system_mobile/features/booking/domain/entities/booking_entity.dart';
import '../../../../core/di/injection.dart';
// import '../../domain/entities/resource_entity.dart';
import '../../domain/usecases/booking_usecases.dart';
import '../../domain/usecases/resource_usecases.dart';
import '../../domain/entities/rating_entity.dart';
import 'booking_state.dart';

// ─── Resource List Notifier ────────────────────────────────────────────────

class ResourceListNotifier extends StateNotifier<ResourceListState> {
  ResourceListNotifier() : super(const ResourceListInitial());

  Future<void> load() async {
  state = const ResourceListLoading();

  try {
    // ✅ Jalankan parallel tapi simpan di variable terpisah
    // sehingga type masing-masing tetap terjaga
    final vehiclesFuture    = sl<GetVehiclesUseCase>()
        .execute(const GetVehiclesParams());
    final roomsFuture       = sl<GetRoomsUseCase>()
        .execute(const GetRoomsParams());
    final categoriesFuture  = sl<GetVehicleCategoriesUseCase>()
        .execute();

    // Tunggu ketiganya selesai
    final vehiclesResult    = await vehiclesFuture;
    final roomsResult       = await roomsFuture;
    final categoriesResult  = await categoriesFuture;

    // Cek failure satu per satu
    if (vehiclesResult.isLeft()) {
      state = ResourceListFailure(
        vehiclesResult.fold((f) => f, (_) => const UnknownFailure()),
      );
      return;
    }

    if (roomsResult.isLeft()) {
      state = ResourceListFailure(
        roomsResult.fold((f) => f, (_) => const UnknownFailure()),
      );
      return;
    }

    if (categoriesResult.isLeft()) {
      state = ResourceListFailure(
        categoriesResult.fold((f) => f, (_) => const UnknownFailure()),
      );
      return;
    }

    // ✅ Semua sukses — extract value dengan getRight()
    state = ResourceListSuccess(
      vehicles:   vehiclesResult.getOrElse((_) => []),
      rooms:      roomsResult.getOrElse((_) => []),
      categories: categoriesResult.getOrElse((_) => []),
    );
  } catch (e, stack) {
    debugPrint('❌ ResourceListNotifier.load() error: $e');
    debugPrint('$stack');
    state = const ResourceListFailure(UnknownFailure());
  }
}

  Future<void> filterVehicles({
    String? search,
    int? categoryId,
    String? status,
  }) async {
    if (state is! ResourceListSuccess) return;
    final current = state as ResourceListSuccess;
    state = const ResourceListLoading();

    final result = await sl<GetVehiclesUseCase>().execute(
      GetVehiclesParams(search: search, categoryId: categoryId, status: status),
    );

    state = result.fold(
      (f) => ResourceListFailure(f),
      (vehicles) => ResourceListSuccess(
        vehicles: vehicles,
        rooms: current.rooms,
        categories: current.categories,
      ),
    );
  }

  Future<void> filterRooms(
      {String? search, String? status, int? minCapacity}) async {
    if (state is! ResourceListSuccess) return;
    final current = state as ResourceListSuccess;
    state = const ResourceListLoading();

    final result = await sl<GetRoomsUseCase>().execute(
      GetRoomsParams(search: search, status: status, minCapacity: minCapacity),
    );

    state = result.fold(
      (f) => ResourceListFailure(f),
      (rooms) => ResourceListSuccess(
        vehicles: current.vehicles,
        rooms: rooms,
        categories: current.categories,
      ),
    );
  }
}

final resourceListProvider =
    StateNotifierProvider<ResourceListNotifier, ResourceListState>(
  (_) => ResourceListNotifier(),
);

// ─── Resource Detail Notifier ──────────────────────────────────────────────

class ResourceDetailNotifier extends StateNotifier<ResourceDetailState> {
  ResourceDetailNotifier() : super(const ResourceDetailInitial());

  Future<void> loadVehicle(int id) async {
    state = const ResourceDetailLoading();
    final result = await sl<GetVehicleByIdUseCase>().execute(id);
    state = result.fold(
      (f) => ResourceDetailFailure(f),
      (v) => ResourceDetailVehicle(v),
    );
  }

  Future<void> loadRoom(int id) async {
    state = const ResourceDetailLoading();
    final result = await sl<GetRoomByIdUseCase>().execute(id);
    state = result.fold(
      (f) => ResourceDetailFailure(f),
      (r) => ResourceDetailRoom(r),
    );
  }

  void reset() => state = const ResourceDetailInitial();
}

final resourceDetailProvider =
    StateNotifierProvider<ResourceDetailNotifier, ResourceDetailState>(
  (_) => ResourceDetailNotifier(),
);

// ─── Create Booking Notifier ───────────────────────────────────────────────

class CreateBookingNotifier extends StateNotifier<CreateBookingState> {
  CreateBookingNotifier() : super(const CreateBookingInitial());

  Future<void> submit({
    required int resourceId,
    required DateTime startDate,
    required DateTime endDate,
    required String purpose,
  }) async {
    state = const CreateBookingLoading();
    final result = await sl<CreateBookingUseCase>().execute(
      CreateBookingParams(
        resourceId: resourceId,
        startDate: startDate,
        endDate: endDate,
        purpose: purpose,
      ),
    );
    state = result.fold(
      (f) => CreateBookingFailure(f),
      (b) => CreateBookingSuccess(b),
    );
  }

  void reset() => state = const CreateBookingInitial();
}

final createBookingProvider =
    StateNotifierProvider<CreateBookingNotifier, CreateBookingState>(
  (_) => CreateBookingNotifier(),
);

// ─── My Bookings Notifier ──────────────────────────────────────────────────

class MyBookingsNotifier extends StateNotifier<MyBookingsState> {
  MyBookingsNotifier() : super(const MyBookingsInitial());

  Future<void> load() async {
    state = const MyBookingsLoading();
    final result = await sl<GetMyBookingsUseCase>().execute();
    state = result.fold(
      (f) => MyBookingsFailure(f),
      (list) => MyBookingsSuccess(list),
    );
  }

  Future<void> loadAll() async {
    state = const MyBookingsLoading();
    final result = await sl<GetAllBookingsUseCase>().execute();
    state = result.fold(
      (f) => MyBookingsFailure(f),
      (list) => MyBookingsSuccess(list),
    );
  }
}

final myBookingsProvider =
    StateNotifierProvider<MyBookingsNotifier, MyBookingsState>(
  (_) => MyBookingsNotifier(),
);

// ─── Booking Detail Notifier ───────────────────────────────────────────────

class BookingDetailNotifier extends StateNotifier<BookingDetailState> {
  BookingDetailNotifier() : super(const BookingDetailInitial());

  Future<void> load(int id) async {
    state = const BookingDetailLoading();
    final result = await sl<GetBookingByIdUseCase>().execute(id);
    state = result.fold(
      (f) => BookingDetailFailure(f),
      (b) => BookingDetailSuccess(b),
    );
  }

  void update(BookingEntity booking) => state = BookingDetailSuccess(booking);
  void reset() => state = const BookingDetailInitial();
}

final bookingDetailProvider =
    StateNotifierProvider<BookingDetailNotifier, BookingDetailState>(
  (_) => BookingDetailNotifier(),
);

// ─── Booking Action Notifier (start / complete) ────────────────────────────

class BookingActionNotifier extends StateNotifier<BookingActionState> {
  BookingActionNotifier() : super(const BookingActionIdle());

  Future<void> start(int bookingId) async {
    state = const BookingActionLoading();
    final result = await sl<StartBookingUseCase>().execute(bookingId);
    state = result.fold(
      (f) => BookingActionFailure(f),
      (b) => BookingActionSuccess(b),
    );
  }

  Future<void> complete(int bookingId) async {
    state = const BookingActionLoading();
    final result = await sl<CompleteBookingUseCase>().execute(bookingId);
    state = result.fold(
      (f) => BookingActionFailure(f),
      (b) => BookingActionSuccess(b),
    );
  }

  void reset() => state = const BookingActionIdle();
}

final bookingActionProvider =
    StateNotifierProvider<BookingActionNotifier, BookingActionState>(
  (_) => BookingActionNotifier(),
);

// ─── Rating Notifier ───────────────────────────────────────────────────────

class RatingNotifier extends StateNotifier<RatingState> {
  RatingNotifier() : super(const RatingInitial());

  Future<void> submit({
    required int bookingId,
    required int rating,
    String? review,
  }) async {
    state = const RatingLoading();
    final result = await sl<SubmitRatingUseCase>().execute(
      CreateRatingParams(bookingId: bookingId, rating: rating, review: review),
    );
    state = result.fold(
      (f) => RatingFailure(f),
      (_) => const RatingSuccess(),
    );
  }

  void reset() => state = const RatingInitial();
}

final ratingProvider = StateNotifierProvider<RatingNotifier, RatingState>(
  (_) => RatingNotifier(),
);
