import '../../domain/entities/booking_entity.dart';
import '../models/resource_model.dart';

class BookingUserModel {
  final int id;
  final String name;
  final String employeeId;
  final String department;

  const BookingUserModel({
    required this.id,
    required this.name,
    required this.employeeId,
    required this.department,
  });

  factory BookingUserModel.fromJson(Map<String, dynamic> json) =>
      BookingUserModel(
        id:          json['id'] as int,
        name:        json['name'] as String,
        employeeId:  json['employeeId'] as String,
        department:  json['department'] as String,
      );

  BookingUserEntity toEntity() => BookingUserEntity(
    id:         id,
    name:       name,
    employeeId: employeeId,
    department: department,
  );
}

class BookingApproverModel {
  final int id;
  final String name;

  const BookingApproverModel({required this.id, required this.name});

  factory BookingApproverModel.fromJson(Map<String, dynamic> json) =>
      BookingApproverModel(
        id:   json['id'] as int,
        name: json['name'] as String,
      );

  BookingApproverEntity toEntity() =>
      BookingApproverEntity(id: id, name: name);
}

class AssignedDriverModel {
  final int id;
  final String name;
  final String phoneNumber;

  const AssignedDriverModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
  });

  factory AssignedDriverModel.fromJson(Map<String, dynamic> json) =>
      AssignedDriverModel(
        id:          json['id'] as int,
        name:        json['name'] as String,
        phoneNumber: json['phoneNumber'] as String,
      );

  AssignedDriverEntity toEntity() => AssignedDriverEntity(
    id:          id,
    name:        name,
    phoneNumber: phoneNumber,
  );
}

class AssignedVehicleModel {
  final int id;
  final String plateNumber;
  final String brand;
  final String model;
  final int capacity;

  const AssignedVehicleModel({
    required this.id,
    required this.plateNumber,
    required this.brand,
    required this.model,
    required this.capacity,
  });

  factory AssignedVehicleModel.fromJson(Map<String, dynamic> json) =>
      AssignedVehicleModel(
        id:          json['id'] as int,
        plateNumber: json['plateNumber'] as String,
        brand:       json['brand'] as String,
        model:       json['model'] as String,
        capacity:    json['capacity'] as int,
      );

  AssignedVehicleEntity toEntity() => AssignedVehicleEntity(
    id:          id,
    plateNumber: plateNumber,
    brand:       brand,
    model:       model,
    capacity:    capacity,
  );
}

class BookingModel {
  final int id;
  final String status;
  final BookingUserModel user;
  final ResourceModel resource;
  final DateTime startDate;
  final DateTime endDate;
  final String purpose;
  final BookingApproverModel? approvedBy;
  final DateTime? approvedAt;
  final DateTime? returnedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final AssignedDriverModel? assignedDriver;
  final AssignedVehicleModel? assignedVehicle;
  final DateTime? assignedAt;

  const BookingModel({
    required this.id,
    required this.status,
    required this.user,
    required this.resource,
    required this.startDate,
    required this.endDate,
    required this.purpose,
    this.approvedBy,
    this.approvedAt,
    this.returnedAt,
    required this.createdAt,
    required this.updatedAt,
    this.assignedDriver,
    this.assignedVehicle,
    this.assignedAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) => BookingModel(
    id:       json['id'] as int,
    status:   json['status'] as String,
    user:     BookingUserModel.fromJson(json['user'] as Map<String, dynamic>),
    resource: ResourceModel.fromJson(json['resource'] as Map<String, dynamic>),
    startDate:  DateTime.parse(json['startDate'] as String),
    endDate:    DateTime.parse(json['endDate'] as String),
    purpose:    json['purpose'] as String,
    approvedBy: json['approvedBy'] != null
        ? BookingApproverModel.fromJson(json['approvedBy'] as Map<String, dynamic>)
        : null,
    approvedAt:  json['approvedAt'] != null ? DateTime.parse(json['approvedAt'] as String) : null,
    returnedAt:  json['returnedAt'] != null ? DateTime.parse(json['returnedAt'] as String) : null,
    createdAt:   DateTime.parse(json['createdAt'] as String),
    updatedAt:   DateTime.parse(json['updatedAt'] as String),
    assignedDriver: json['assignedDriver'] != null
        ? AssignedDriverModel.fromJson(json['assignedDriver'] as Map<String, dynamic>)
        : null,
    assignedVehicle: json['assignedVehicle'] != null
        ? AssignedVehicleModel.fromJson(json['assignedVehicle'] as Map<String, dynamic>)
        : null,
    assignedAt: json['assignedAt'] != null ? DateTime.parse(json['assignedAt'] as String) : null,
  );

  BookingEntity toEntity() => BookingEntity(
    id:             id,
    status:         BookingStatusX.fromString(status),
    user:           user.toEntity(),
    resource:       resource.toEntity(),
    startDate:      startDate,
    endDate:        endDate,
    purpose:        purpose,
    approvedBy:     approvedBy?.toEntity(),
    approvedAt:     approvedAt,
    returnedAt:     returnedAt,
    createdAt:      createdAt,
    updatedAt:      updatedAt,
    assignedDriver:  assignedDriver?.toEntity(),
    assignedVehicle: assignedVehicle?.toEntity(),
    assignedAt:      assignedAt,
  );
}

class RatingModel {
  final int id;
  final int bookingId;
  final int driverId;
  final int ratedById;
  final int rating;
  final String? review;
  final DateTime createdAt;

  const RatingModel({
    required this.id,
    required this.bookingId,
    required this.driverId,
    required this.ratedById,
    required this.rating,
    this.review,
    required this.createdAt,
  });

  factory RatingModel.fromJson(Map<String, dynamic> json) => RatingModel(
    id:        json['id'] as int,
    bookingId: json['bookingId'] as int,
    driverId:  json['driverId'] as int,
    ratedById: json['ratedById'] as int,
    rating:    json['rating'] as int,
    review:    json['review'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}