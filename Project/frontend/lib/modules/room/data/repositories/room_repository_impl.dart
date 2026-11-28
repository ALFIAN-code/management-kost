import 'dart:typed_data';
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
  Future<RoomTypeEntity> updateRoomType({
    required String id,
    required String name,
    required List<String> facilities,
  }) => _remoteDatasource.updateRoomType(
    id: id,
    name: name,
    facilities: facilities,
  );

  @override
  Future<void> deleteRoomType(String id) =>
      _remoteDatasource.deleteRoomType(id);

  @override
  Future<List<RoomEntity>> getRooms({
    int? floor,
    String? roomTypeId,
    String? physicalStatus,
    String? query,
  }) => _remoteDatasource.fetchRooms(
    floor: floor,
    roomTypeId: roomTypeId,
    physicalStatus: physicalStatus,
    query: query,
  );

  @override
  Future<RoomEntity> getRoomById(String roomId, {String? catalogBuildingId}) {
    if (catalogBuildingId != null && catalogBuildingId.isNotEmpty) {
      return _remoteDatasource.fetchCatalogRoomById(roomId, catalogBuildingId);
    }
    return _remoteDatasource.fetchRoomById(roomId);
  }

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
  Future<List<RoomEntity>> batchCreateRooms({
    required String roomTypeId,
    required String prefix,
    required int startNumber,
    required int count,
    required int floor,
    required int capacity,
    required String basePrice,
    String? description,
  }) => _remoteDatasource.batchCreateRooms(
    roomTypeId: roomTypeId,
    prefix: prefix,
    startNumber: startNumber,
    count: count,
    floor: floor,
    capacity: capacity,
    basePrice: basePrice,
    description: description,
  );

  @override
  Future<RoomEntity> updateRoom({
    required String roomId,
    String? roomTypeId,
    String? roomNumber,
    int? floor,
    int? capacity,
    String? basePrice,
    String? physicalStatus,
    String? description,
  }) => _remoteDatasource.updateRoom(
    roomId: roomId,
    roomTypeId: roomTypeId,
    roomNumber: roomNumber,
    floor: floor,
    capacity: capacity,
    basePrice: basePrice,
    physicalStatus: physicalStatus,
    description: description,
  );

  @override
  Future<RoomEntity> updateRoomPhysicalStatus(
    String roomId,
    String physicalStatus,
  ) => _remoteDatasource.updateRoomStatus(roomId, physicalStatus);

  @override
  Future<void> deleteRoom(String roomId) =>
      _remoteDatasource.deleteRoom(roomId);

  @override
  Future<RoomImageEntity> uploadRoomImage({
    required String roomId,
    required Uint8List bytes,
    required String filename,
    bool isPrimary = false,
  }) => _remoteDatasource.uploadRoomImage(
    roomId: roomId,
    bytes: bytes,
    filename: filename,
    isPrimary: isPrimary,
  );

  @override
  Future<void> deleteRoomImage(String roomId, String imageId) =>
      _remoteDatasource.deleteRoomImage(roomId, imageId);

  @override
  Future<List<RoomEntity>> getPublicCatalog(String buildingId) =>
      _remoteDatasource.fetchPublicCatalog(buildingId);
}
