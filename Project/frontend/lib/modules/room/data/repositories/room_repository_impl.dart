import '../../domain/entities/room.dart';
import '../../domain/repositories/room_repository.dart';
import '../datasources/room_remote_datasource.dart';

class RoomRepositoryImpl implements RoomRepository {
  const RoomRepositoryImpl(this._remoteDatasource);

  final RoomRemoteDatasource _remoteDatasource;

  @override
  Future<List<RoomTypeEntity>> getRoomTypes() =>
      _remoteDatasource.fetchRoomTypes();

  @override
  Future<RoomTypeEntity> createRoomType({
    required String name,
    required List<String> facilities,
  }) => _remoteDatasource.createRoomType(name: name, facilities: facilities);

  @override
  Future<List<RoomEntity>> getRooms({
    int? floor,
    String? physicalStatus,
    String? query,
  }) => _remoteDatasource.fetchRooms(
    floor: floor,
    physicalStatus: physicalStatus,
    query: query,
  );

  @override
  Future<RoomEntity> createRoom({
    required String roomTypeId,
    required String roomNumber,
    required int floor,
    required int capacity,
    required String basePrice,
    String? description,
  }) => _remoteDatasource.createRoom(
    roomTypeId: roomTypeId,
    roomNumber: roomNumber,
    floor: floor,
    capacity: capacity,
    basePrice: basePrice,
    description: description,
  );

  @override
  Future<RoomEntity> updateRoomPhysicalStatus(
    String roomId,
    String physicalStatus,
  ) => _remoteDatasource.updateRoomStatus(roomId, physicalStatus);

  @override
  Future<List<RoomEntity>> getPublicCatalog(String buildingId) =>
      _remoteDatasource.fetchPublicCatalog(buildingId);
}
