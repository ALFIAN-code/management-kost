import 'package:equatable/equatable.dart';

class RoomTypeEntity extends Equatable {
  const RoomTypeEntity({
    required this.id,
    required this.buildingId,
    required this.name,
    required this.facilities,
  });

  final String id;
  final String buildingId;
  final String name;
  final List<String> facilities;

  @override
  List<Object?> get props => [id, buildingId, name, facilities];
}

class RoomImageEntity extends Equatable {
  const RoomImageEntity({
    required this.id,
    required this.imageUrl,
    required this.isPrimary,
    required this.sortOrder,
  });

  final String id;
  final String imageUrl;
  final bool isPrimary;
  final int sortOrder;

  @override
  List<Object?> get props => [id, imageUrl, isPrimary, sortOrder];
}

class RoomEntity extends Equatable {
  const RoomEntity({
    required this.id,
    required this.buildingId,
    required this.roomNumber,
    required this.floor,
    required this.capacity,
    required this.physicalStatus,
    required this.basePrice,
    required this.roomTypeName,
    this.roomTypeId,
    this.facilities = const [],
    this.description,
    this.images = const [],
  });

  final String id;
  final String buildingId;
  final String roomNumber;
  final int floor;
  final int capacity;
  final String physicalStatus;
  final String basePrice;
  final String roomTypeName;
  final String? roomTypeId;
  final List<String> facilities;
  final String? description;
  final List<RoomImageEntity> images;

  RoomImageEntity? get primaryImage {
    if (images.isEmpty) return null;
    return images.firstWhere((e) => e.isPrimary, orElse: () => images.first);
  }

  @override
  List<Object?> get props => [
    id,
    buildingId,
    roomNumber,
    floor,
    capacity,
    physicalStatus,
    basePrice,
    roomTypeName,
    roomTypeId,
    facilities,
    description,
    images,
  ];
}
