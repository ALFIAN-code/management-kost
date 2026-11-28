import '../entities/room.dart';

abstract class RoomRepository {
  Future<List<RoomTypeEntity>> getRoomTypes();
  Future<RoomTypeEntity> createRoomType({
    required String name,
    required List<String> facilities,
  });
  Future<List<RoomEntity>> getRooms({
    int? floor,
    String? physicalStatus,
    String? query,
  });
  Future<RoomEntity> createRoom({
    required String roomTypeId,
    required String roomNumber,
    required int floor,
    required int capacity,
    required String basePrice,
    String? description,
  });
  Future<RoomEntity> updateRoomPhysicalStatus(
    String roomId,
    String physicalStatus,
  );
  Future<List<RoomEntity>> getPublicCatalog(String buildingId);
}
