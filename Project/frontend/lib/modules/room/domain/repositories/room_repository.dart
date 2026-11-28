import 'dart:typed_data';
import '../entities/room.dart';

abstract class RoomRepository {
  Future<List<RoomTypeEntity>> getRoomTypes();
  Future<RoomTypeEntity> createRoomType({
    required String name,
    required List<String> facilities,
  });
  Future<RoomTypeEntity> updateRoomType({
    required String id,
    required String name,
    required List<String> facilities,
  }) => throw UnimplementedError();
  Future<void> deleteRoomType(String id) => throw UnimplementedError();

  Future<List<RoomEntity>> getRooms({
    int? floor,
    String? roomTypeId,
    String? physicalStatus,
    String? query,
  });
  Future<RoomEntity> getRoomById(String roomId, {String? catalogBuildingId}) =>
      throw UnimplementedError();
  Future<RoomEntity> createRoom({
    required String roomTypeId,
    required String roomNumber,
    required int floor,
    required int capacity,
    required String basePrice,
    String? description,
  });
  Future<List<RoomEntity>> batchCreateRooms({
    required String roomTypeId,
    required String prefix,
    required int startNumber,
    required int count,
    required int floor,
    required int capacity,
    required String basePrice,
    String? description,
  }) => throw UnimplementedError();
  Future<RoomEntity> updateRoom({
    required String roomId,
    String? roomTypeId,
    String? roomNumber,
    int? floor,
    int? capacity,
    String? basePrice,
    String? physicalStatus,
    String? description,
  }) => throw UnimplementedError();
  Future<RoomEntity> updateRoomPhysicalStatus(
    String roomId,
    String physicalStatus,
  );
  Future<void> deleteRoom(String roomId) => throw UnimplementedError();
  Future<RoomImageEntity> uploadRoomImage({
    required String roomId,
    required Uint8List bytes,
    required String filename,
    bool isPrimary = false,
  }) => throw UnimplementedError();
  Future<void> deleteRoomImage(String roomId, String imageId) =>
      throw UnimplementedError();
  Future<List<RoomEntity>> getPublicCatalog(String buildingId);
}
