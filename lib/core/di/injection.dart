import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../network/network_module.dart';
import '../storage/token_storage.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';

import '../../features/booking/data/datasources/booking_remote_datasource.dart';
import '../../features/booking/data/datasources/resource_remote_datasource.dart';
import '../../features/booking/data/repositories/booking_repository_impl.dart';
import '../../features/booking/data/repositories/resource_repository_impl.dart';
import '../../features/booking/domain/repositories/booking_repository.dart';
import '../../features/booking/domain/repositories/resource_repository.dart';
import '../../features/booking/domain/usecases/booking_usecases.dart';
import '../../features/booking/domain/usecases/resource_usecases.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  _registerCore();
  _registerNetwork();
  _registerDataSources();
  _registerRepositories();
  _registerUseCases();
  _registerBookingFeature();
}

void _registerCore() {
  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    ),
  );

  sl.registerLazySingleton<TokenStorage>(
    () => TokenStorage(sl<FlutterSecureStorage>()),
  );
}

void _registerNetwork() {
  sl.registerLazySingleton<Dio>(
    () => NetworkModule.createDio(sl<TokenStorage>()),
  );
}

void _registerDataSources() {
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl<Dio>()),
  );
}

void _registerRepositories() {
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      sl<AuthRemoteDataSource>(),
      sl<TokenStorage>(),
    ),
  );
}

void _registerUseCases() {
  sl
    ..registerLazySingleton(() => LoginUseCase(sl<AuthRepository>()))
    ..registerLazySingleton(() => RefreshTokenUseCase(sl<AuthRepository>()))
    ..registerLazySingleton(() => ForgotPasswordUseCase(sl<AuthRepository>()))
    ..registerLazySingleton(() => VerifyOtpUseCase(sl<AuthRepository>()))
    ..registerLazySingleton(() => ResetPasswordUseCase(sl<AuthRepository>()))
    ..registerLazySingleton(() => LogoutUseCase(sl<AuthRepository>()))
    ..registerLazySingleton(() => GetCurrentUserUseCase(sl<AuthRepository>()));
}

void _registerBookingFeature() {
  // DataSources
  sl.registerLazySingleton<ResourceRemoteDataSource>(
    () => ResourceRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<BookingRemoteDataSource>(
    () => BookingRemoteDataSourceImpl(sl<Dio>()),
  );

  // Repositories
  sl.registerLazySingleton<ResourceRepository>(
    () => ResourceRepositoryImpl(sl<ResourceRemoteDataSource>()),
  );
  sl.registerLazySingleton<BookingRepository>(
    () => BookingRepositoryImpl(sl<BookingRemoteDataSource>()),
  );

  // Use Cases — Resource
  sl
    ..registerLazySingleton(() => GetVehiclesUseCase(sl<ResourceRepository>()))
    ..registerLazySingleton(
        () => GetVehicleByIdUseCase(sl<ResourceRepository>()))
    ..registerLazySingleton(
        () => GetVehicleCategoriesUseCase(sl<ResourceRepository>()))
    ..registerLazySingleton(() => GetRoomsUseCase(sl<ResourceRepository>()))
    ..registerLazySingleton(() => GetRoomByIdUseCase(sl<ResourceRepository>()));

  // Use Cases — Booking
  sl
    ..registerLazySingleton(() => CreateBookingUseCase(sl<BookingRepository>()))
    ..registerLazySingleton(() => GetMyBookingsUseCase(sl<BookingRepository>()))
    ..registerLazySingleton(
        () => GetAllBookingsUseCase(sl<BookingRepository>()))
    ..registerLazySingleton(
        () => GetBookingByIdUseCase(sl<BookingRepository>()))
    ..registerLazySingleton(() => StartBookingUseCase(sl<BookingRepository>()))
    ..registerLazySingleton(
        () => CompleteBookingUseCase(sl<BookingRepository>()))
    ..registerLazySingleton(() => SubmitRatingUseCase(sl<BookingRepository>()));
}
