import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/resource_entity.dart';
import '../../domain/repositories/resource_repository.dart';
import '../datasources/resource_remote_datasource.dart';

class ResourceRepositoryImpl implements ResourceRepository {
  final ResourceRemoteDataSource _dataSource;
  const ResourceRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, List<VehicleEntity>>> getVehicles({
    int page = 1, int limit = 20,
    String? search, int? categoryId, String? status,
  }) async {
    try {
      final models = await _dataSource.getVehicles(
        page: page, limit: limit,
        search: search, categoryId: categoryId, status: status,
      );
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }

  @override
  Future<Either<Failure, VehicleEntity>> getVehicleById(int id) async {
    try {
      final model = await _dataSource.getVehicleById(id);
      return Right(model.toEntity());
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }

  @override
  Future<Either<Failure, List<VehicleCategoryEntity>>> getVehicleCategories() async {
    try {
      final models = await _dataSource.getVehicleCategories();
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }

  @override
  Future<Either<Failure, List<RoomEntity>>> getRooms({
    int page = 1, int limit = 20,
    String? search, String? status, int? minCapacity,
  }) async {
    try {
      final models = await _dataSource.getRooms(
        page: page, limit: limit,
        search: search, status: status, minCapacity: minCapacity,
      );
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }

  @override
  Future<Either<Failure, RoomEntity>> getRoomById(int id) async {
    try {
      final model = await _dataSource.getRoomById(id);
      return Right(model.toEntity());
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }
}