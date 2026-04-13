/// Tipe resource
enum ResourceType { vehicle, room }

/// Status resource
enum ResourceStatus { available, maintenance, inactive }

extension ResourceStatusX on ResourceStatus {
  String get label => switch (this) {
    ResourceStatus.available  => 'Available',
    ResourceStatus.maintenance => 'Maintenance',
    ResourceStatus.inactive   => 'Inactive',
  };

  static ResourceStatus fromString(String s) => switch (s.toUpperCase()) {
    'AVAILABLE'   => ResourceStatus.available,
    'MAINTENANCE' => ResourceStatus.maintenance,
    _             => ResourceStatus.inactive,
  };
}

// ─── Base Resource ─────────────────────────────────────────────────────────

class ResourceEntity {
  final int id;
  final String name;
  final ResourceType type;
  final ResourceStatus status;

  const ResourceEntity({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
  });

  bool get isAvailable => status == ResourceStatus.available;
}

// ─── Vehicle Category ──────────────────────────────────────────────────────

class VehicleCategoryEntity {
  final int id;
  final String name;

  const VehicleCategoryEntity({required this.id, required this.name});
}

// ─── Vehicle Entity ────────────────────────────────────────────────────────

class VehicleEntity {
  final int id;
  final ResourceEntity resource;
  final String plateNumber;
  final String brand;
  final String model;
  final int year;
  final int currentOdometer;
  final int capacity;
  final VehicleCategoryEntity category;

  const VehicleEntity({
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

  String get displayName => '$brand $model';
  String get fullName    => '$brand $model - $plateNumber';
  bool get isAvailable   => resource.isAvailable;
}

// ─── Room Entity ───────────────────────────────────────────────────────────

class RoomEntity {
  final int id;
  final ResourceEntity resource;
  final String location;
  final int capacity;

  const RoomEntity({
    required this.id,
    required this.resource,
    required this.location,
    required this.capacity,
  });

  String get name      => resource.name;
  bool get isAvailable => resource.isAvailable;
}