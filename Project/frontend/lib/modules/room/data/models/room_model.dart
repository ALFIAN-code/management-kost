import '../../domain/entities/room.dart';

class RoomModel {
  const RoomModel._();

  static RoomTypeEntity roomTypeFromJson(Map<String, dynamic> json) {
    final rawFac = json['facilities'];
    return RoomTypeEntity(
      id: json['id']?.toString() ?? '',
      buildingId: json['buildingId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      facilities: rawFac is List
          ? rawFac.map((e) => e.toString()).toList()
          : const [],
    );
  }

  static RoomImageEntity imageFromJson(Map<String, dynamic> json) {
    return RoomImageEntity(
      id: json['id']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? '',
      isPrimary: json['isPrimary'] == true,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }

  static RoomEntity roomFromJson(Map<String, dynamic> json) {
    final rawType = json['roomType'];
    final typeName = rawType is Map<String, dynamic>
        ? rawType['name']?.toString() ?? '-'
        : (json['roomTypeName']?.toString() ?? '-');
    final typeId = rawType is Map<String, dynamic>
        ? rawType['id']?.toString()
        : json['roomTypeId']?.toString();
    final rawFacilities = rawType is Map<String, dynamic>
        ? rawType['facilities']
        : json['facilities'];
    final facilities = rawFacilities is List
        ? rawFacilities.map((e) => e.toString()).toList()
        : const <String>[];

    final rawImages = json['images'];
    return RoomEntity(
      id: json['id']?.toString() ?? '',
      buildingId: json['buildingId']?.toString() ?? '',
      roomNumber: json['roomNumber']?.toString() ?? '',
      floor: (json['floor'] as num?)?.toInt() ?? 1,
      capacity: (json['capacity'] as num?)?.toInt() ?? 1,
      physicalStatus: json['physicalStatus']?.toString() ?? 'available',
      basePrice: json['basePrice']?.toString() ?? '0.00',
      roomTypeName: typeName,
      roomTypeId: typeId,
      facilities: facilities,
      description: json['description']?.toString(),
      images: rawImages is List
          ? rawImages
                .whereType<Map<String, dynamic>>()
                .map(imageFromJson)
                .toList()
          : const [],
    );
  }
}
