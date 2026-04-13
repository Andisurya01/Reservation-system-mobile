import 'package:dio/dio.dart';
import '../models/resource_model.dart';

abstract class ResourceRemoteDataSource {
  Future<List<VehicleModel>> getVehicles({
    int page = 1,
    int limit = 20,
    String? search,
    int? categoryId,
    String? status,
  });

  Future<VehicleModel> getVehicleById(int id);

  Future<List<VehicleCategoryModel>> getVehicleCategories();

  Future<List<RoomModel>> getRooms({
    int page = 1,
    int limit = 20,
    String? search,
    String? status,
    int? minCapacity,
  });

  Future<RoomModel> getRoomById(int id);
}

class ResourceRemoteDataSourceImpl implements ResourceRemoteDataSource {
  final Dio _dio;
  const ResourceRemoteDataSourceImpl(this._dio);

  @override
  Future<List<VehicleModel>> getVehicles({
    int page = 1,
    int limit = 20,
    String? search,
    int? categoryId,
    String? status,
  }) async {
    final response = await _dio.get(
      '/vehicles',
      queryParameters: {
        'page':  page,
        'limit': limit,
        if (search != null)     'search':     search,
        if (categoryId != null) 'categoryId': categoryId,
        if (status != null)     'status':     status,
      },
    );
    final data = response.data['data'] as List;
    return data.map((e) => VehicleModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<VehicleModel> getVehicleById(int id) async {
    final response = await _dio.get('/vehicles/$id');
    return VehicleModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<VehicleCategoryModel>> getVehicleCategories() async {
    final response = await _dio.get('/vehicles/categories');
    final data = response.data['data'] as List;
    return data
        .map((e) => VehicleCategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<RoomModel>> getRooms({
    int page = 1,
    int limit = 20,
    String? search,
    String? status,
    int? minCapacity,
  }) async {
    final response = await _dio.get(
      '/rooms',
      queryParameters: {
        'page':  page,
        'limit': limit,
        if (search != null)      'search':      search,
        if (status != null)      'status':      status,
        if (minCapacity != null) 'minCapacity': minCapacity,
      },
    );
    final data = response.data['data'] as List;
    return data.map((e) => RoomModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<RoomModel> getRoomById(int id) async {
    final response = await _dio.get('/rooms/$id');
    return RoomModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }
}