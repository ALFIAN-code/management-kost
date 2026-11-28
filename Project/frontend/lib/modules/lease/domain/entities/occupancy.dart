import 'package:equatable/equatable.dart';

class OccupancyEntity extends Equatable {
  const OccupancyEntity({
    required this.id,
    required this.buildingId,
    required this.roomId,
    required this.primaryUserId,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.agreedPrice,
    this.roomNumber,
    this.roomTypeName,
    this.residentName,
    this.residentEmail,
  });

  final String id;
  final String buildingId;
  final String roomId;
  final String primaryUserId;
  final String startDate;
  final String endDate;
  final String status;
  final String agreedPrice;
  final String? roomNumber;
  final String? roomTypeName;
  final String? residentName;
  final String? residentEmail;

  @override
  List<Object?> get props => [
    id,
    buildingId,
    roomId,
    primaryUserId,
    startDate,
    endDate,
    status,
    agreedPrice,
    roomNumber,
    roomTypeName,
    residentName,
    residentEmail,
  ];
}

class DashboardOccupant extends Equatable {
  const DashboardOccupant({
    required this.occupancyId,
    required this.status,
    required this.startDate,
    required this.endDate,
    this.residentName,
    this.residentEmail,
  });

  final String occupancyId;
  final String status;
  final String startDate;
  final String endDate;
  final String? residentName;
  final String? residentEmail;

  @override
  List<Object?> get props => [
    occupancyId,
    status,
    startDate,
    endDate,
    residentName,
    residentEmail,
  ];
}

class DashboardRoomUnit extends Equatable {
  const DashboardRoomUnit({
    required this.id,
    required this.roomNumber,
    required this.floor,
    required this.capacity,
    required this.physicalStatus,
    required this.basePrice,
    required this.roomTypeName,
    required this.occupancyState,
    required this.activeSlots,
    this.occupants = const [],
  });

  final String id;
  final String roomNumber;
  final int floor;
  final int capacity;
  final String physicalStatus;
  final String basePrice;
  final String roomTypeName;
  final String occupancyState;
  final int activeSlots;
  final List<DashboardOccupant> occupants;

  @override
  List<Object?> get props => [
    id,
    roomNumber,
    floor,
    capacity,
    physicalStatus,
    basePrice,
    roomTypeName,
    occupancyState,
    activeSlots,
    occupants,
  ];
}

class OccupancyDashboardSummary extends Equatable {
  const OccupancyDashboardSummary({
    required this.totalRooms,
    required this.occupiedRooms,
    required this.reservedRooms,
    required this.availableRooms,
    required this.underMaintenanceRooms,
    required this.occupancyRate,
  });

  final int totalRooms;
  final int occupiedRooms;
  final int reservedRooms;
  final int availableRooms;
  final int underMaintenanceRooms;
  final double occupancyRate;

  @override
  List<Object?> get props => [
    totalRooms,
    occupiedRooms,
    reservedRooms,
    availableRooms,
    underMaintenanceRooms,
    occupancyRate,
  ];
}

class OccupancyDashboardData extends Equatable {
  const OccupancyDashboardData({required this.summary, required this.units});

  final OccupancyDashboardSummary summary;
  final List<DashboardRoomUnit> units;

  @override
  List<Object?> get props => [summary, units];
}
