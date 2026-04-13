import '../../domain/entities/resource_entity.dart';

class ResourceModel {
  final int id;
  final String name;
  final String type;
  final String status;

  const ResourceModel({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
  });

  factory ResourceModel.fromJson(Map<String, dynamic> json) => ResourceModel(
    id:     json['id'] as int,
    name:   json['name'] as String,
    type:   json['type'] as String,
    status: json['status'] as String,
  );

  ResourceEntity toEntity() => ResourceEntity(
    id:     id,
    name:   name,
    type:   type == 'VEHICLE' ? ResourceType.vehicle : ResourceType.room,
    status: ResourceStatusX.fromString(status),
  );
}

class VehicleCategoryModel {
  final int id;
  final String name;

  const VehicleCategoryModel({required this.id, required this.name});

  factory VehicleCategoryModel.fromJson(Map<String, dynamic> json) =>
      VehicleCategoryModel(
        id:   json['id'] as int,
        name: json['name'] as String,
      );

  VehicleCategoryEntity toEntity() =>
      VehicleCategoryEntity(id: id, name: name);
}

class VehicleModel {
  final int id;
  final ResourceModel resource;
  final String plateNumber;
  final String brand;
  final String model;
  final int year;
  final int currentOdometer;
  final int capacity;
  final VehicleCategoryModel category;

  const VehicleModel({
    required this.id,
    required this.resource,
    required this.plateNumber,
    required this.brand,
    required this.model,
    required this.year,
    required this.currentOdometer,
    required this.capacity,
    required this.category,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) => VehicleModel(
    id:              json['id'] as int,
    resource:        ResourceModel.fromJson(json['resource'] as Map<String, dynamic>),
    plateNumber:     json['plateNumber'] as String,
    brand:           json['brand'] as String,
    model:           json['model'] as String,
    year:            json['year'] as int,
    currentOdometer: json['currentOdometer'] as int,
    capacity:        json['capacity'] as int,
    category:        VehicleCategoryModel.fromJson(json['category'] as Map<String, dynamic>),
  );

  VehicleEntity toEntity() => VehicleEntity(
    id:              id,
    resource:        resource.toEntity(),
    plateNumber:     plateNumber,
    brand:           brand,
    model:           model,
    year:            year,
    currentOdometer: currentOdometer,
    capacity:        capacity,
    category:        category.toEntity(),
  );
}

class RoomModel {
  final int id;
  final ResourceModel resource;
  final String location;
  final int capacity;

  const RoomModel({
    required this.id,
    required this.resource,
    required this.location,
    required this.capacity,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) => RoomModel(
    id:       json['id'] as int,
    resource: ResourceModel.fromJson(json['resource'] as Map<String, dynamic>),
    location: json['location'] as String,
    capacity: json['capacity'] as int,
  );

  RoomEntity toEntity() => RoomEntity(
    id:       id,
    resource: resource.toEntity(),
    location: location,
    capacity: capacity,
  );
}