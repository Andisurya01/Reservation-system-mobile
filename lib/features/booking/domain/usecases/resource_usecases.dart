import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/resource_entity.dart';
import '../repositories/resource_repository.dart';

class GetVehiclesParams {
  final int page;
  final int limit;
  final String? search;
  final int? categoryId;
  final String? status;

  const GetVehiclesParams({
    this.page = 1,
    this.limit = 20,
    this.search,
    this.categoryId,
    this.status,
  });
}

class GetVehiclesUseCase {
  final ResourceRepository _repository;
  GetVehiclesUseCase(this._repository);

  Future<Either<Failure, List<VehicleEntity>>> execute(
    GetVehiclesParams params,
  ) =>
      _repository.getVehicles(
        page: params.page,
        limit: params.limit,
        search: params.search,
        categoryId: params.categoryId,
        status: params.status,
      );
}

class GetVehicleByIdUseCase {
  final ResourceRepository _repository;
  GetVehicleByIdUseCase(this._repository);

  Future<Either<Failure, VehicleEntity>> execute(int id) =>
      _repository.getVehicleById(id);
}

class GetVehicleCategoriesUseCase {
  final ResourceRepository _repository;
  GetVehicleCategoriesUseCase(this._repository);

  Future<Either<Failure, List<VehicleCategoryEntity>>> execute() =>
      _repository.getVehicleCategories();
}

class GetRoomsParams {
  final int page;
  final int limit;
  final String? search;
  final String? status;
  final int? minCapacity;

  const GetRoomsParams({
    this.page = 1,
    this.limit = 20,
    this.search,
    this.status,
    this.minCapacity,
  });
}

class GetRoomsUseCase {
  final ResourceRepository _repository;
  GetRoomsUseCase(this._repository);

  Future<Either<Failure, List<RoomEntity>>> execute(GetRoomsParams params) =>
      _repository.getRooms(
        page: params.page,
        limit: params.limit,
        search: params.search,
        status: params.status,
        minCapacity: params.minCapacity,
      );
}

class GetRoomByIdUseCase {
  final ResourceRepository _repository;
  GetRoomByIdUseCase(this._repository);

  Future<Either<Failure, RoomEntity>> execute(int id) =>
      _repository.getRoomById(id);
}