import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/resource_entity.dart';

abstract class ResourceRepository {
  Future<Either<Failure, List<VehicleEntity>>> getVehicles({
    int page = 1,
    int limit = 20,
    String? search,
    int? categoryId,
    String? status,
  });

  Future<Either<Failure, VehicleEntity>> getVehicleById(int id);

  Future<Either<Failure, List<VehicleCategoryEntity>>> getVehicleCategories();

  Future<Either<Failure, List<RoomEntity>>> getRooms({
    int page = 1,
    int limit = 20,
    String? search,
    String? status,
    int? minCapacity,
  });

  Future<Either<Failure, RoomEntity>> getRoomById(int id);
}