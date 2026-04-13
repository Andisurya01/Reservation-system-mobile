import 'resource_entity.dart';

enum BookingStatus {
  pending,
  approved,
  rejected,
  ongoing,
  completed,
  cancelled,
  overdue,
}

extension BookingStatusX on BookingStatus {
  String get label => switch (this) {
    BookingStatus.pending   => 'Pending Approval',
    BookingStatus.approved  => 'Approved',
    BookingStatus.rejected  => 'Rejected',
    BookingStatus.ongoing   => 'Ongoing',
    BookingStatus.completed => 'Completed',
    BookingStatus.cancelled => 'Cancelled',
    BookingStatus.overdue   => 'Overdue',
  };

  static BookingStatus fromString(String s) => switch (s.toUpperCase()) {
    'PENDING'   => BookingStatus.pending,
    'APPROVED'  => BookingStatus.approved,
    'REJECTED'  => BookingStatus.rejected,
    'ONGOING'   => BookingStatus.ongoing,
    'COMPLETED' => BookingStatus.completed,
    'CANCELLED' => BookingStatus.cancelled,
    'OVERDUE'   => BookingStatus.overdue,
    _           => BookingStatus.pending,
  };

  bool get isActive => this == BookingStatus.approved ||
      this == BookingStatus.ongoing ||
      this == BookingStatus.pending;

  bool get canCancel => this == BookingStatus.pending ||
      this == BookingStatus.approved;

  bool get isFinished => this == BookingStatus.completed ||
      this == BookingStatus.cancelled ||
      this == BookingStatus.rejected ||
      this == BookingStatus.overdue;
}

// ─── Nested entities ───────────────────────────────────────────────────────

class BookingUserEntity {
  final int id;
  final String name;
  final String employeeId;
  final String department;

  const BookingUserEntity({
    required this.id,
    required this.name,
    required this.employeeId,
    required this.department,
  });

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.substring(0, 2).toUpperCase();
  }
}

class BookingApproverEntity {
  final int id;
  final String name;

  const BookingApproverEntity({required this.id, required this.name});
}

class AssignedDriverEntity {
  final int id;
  final String name;
  final String phoneNumber;

  const AssignedDriverEntity({
    required this.id,
    required this.name,
    required this.phoneNumber,
  });
}

class AssignedVehicleEntity {
  final int id;
  final String plateNumber;
  final String brand;
  final String model;
  final int capacity;

  const AssignedVehicleEntity({
    required this.id,
    required this.plateNumber,
    required this.brand,
    required this.model,
    required this.capacity,
  });

  String get displayName => '$brand $model';
}

// ─── Booking Entity ────────────────────────────────────────────────────────

class BookingEntity {
  final int id;
  final BookingStatus status;
  final BookingUserEntity user;
  final ResourceEntity resource;
  final DateTime startDate;
  final DateTime endDate;
  final String purpose;
  final BookingApproverEntity? approvedBy;
  final DateTime? approvedAt;
  final DateTime? returnedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final AssignedDriverEntity? assignedDriver;
  final AssignedVehicleEntity? assignedVehicle;
  final DateTime? assignedAt;

  const BookingEntity({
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

  bool get isVehicleBooking => resource.type == ResourceType.vehicle;
  bool get isRoomBooking    => resource.type == ResourceType.room;

  Duration get duration => endDate.difference(startDate);

  /// Driver boleh tekan Start 30 menit sebelum jadwal
  bool get canStartNow {
    final now = DateTime.now();
    final thirtyMinBefore = startDate.subtract(const Duration(minutes: 30));
    return now.isAfter(thirtyMinBefore) && status == BookingStatus.approved;
  }
}