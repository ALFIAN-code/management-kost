import 'dart:typed_data';
import '../entities/room.dart';
import '../repositories/room_repository.dart';

class GetRoomDetailUseCase {
  const GetRoomDetailUseCase(this._repository);
  final RoomRepository _repository;

  Future<RoomEntity> call(String roomId, {String? catalogBuildingId}) =>
      _repository.getRoomById(roomId, catalogBuildingId: catalogBuildingId);
}

class UpdateRoomUseCase {
  const UpdateRoomUseCase(this._repository);
  final RoomRepository _repository;

  Future<RoomEntity> call({
    required String roomId,
    String? roomTypeId,
    String? roomNumber,
    int? floor,
    int? capacity,
    String? basePrice,
    String? physicalStatus,
    String? description,
  }) => _repository.updateRoom(
    roomId: roomId,
    roomTypeId: roomTypeId,
    roomNumber: roomNumber,
    floor: floor,
    capacity: capacity,
    basePrice: basePrice,
    physicalStatus: physicalStatus,
    description: description,
  );
}

class DeleteRoomUseCase {
  const DeleteRoomUseCase(this._repository);
  final RoomRepository _repository;

  Future<void> call(String roomId) => _repository.deleteRoom(roomId);
}

class BatchCreateRoomsUseCase {
  const BatchCreateRoomsUseCase(this._repository);
  final RoomRepository _repository;

  Future<List<RoomEntity>> call({
    required String roomTypeId,
    required String prefix,
    required int startNumber,
    required int count,
    required int floor,
    required int capacity,
    required String basePrice,
    String? description,
  }) => _repository.batchCreateRooms(
    roomTypeId: roomTypeId,
    prefix: prefix,
    startNumber: startNumber,
    count: count,
    floor: floor,
    capacity: capacity,
    basePrice: basePrice,
    description: description,
  );
}

class UpdateRoomTypeUseCase {
  const UpdateRoomTypeUseCase(this._repository);
  final RoomRepository _repository;

  Future<RoomTypeEntity> call({
    required String id,
    required String name,
    required List<String> facilities,
  }) => _repository.updateRoomType(id: id, name: name, facilities: facilities);
}

class DeleteRoomTypeUseCase {
  const DeleteRoomTypeUseCase(this._repository);
  final RoomRepository _repository;

  Future<void> call(String id) => _repository.deleteRoomType(id);
}

class UploadRoomImageUseCase {
  const UploadRoomImageUseCase(this._repository);
  final RoomRepository _repository;

  Future<RoomImageEntity> call({
    required String roomId,
    required Uint8List bytes,
    required String filename,
    bool isPrimary = false,
  }) => _repository.uploadRoomImage(
    roomId: roomId,
    bytes: bytes,
    filename: filename,
    isPrimary: isPrimary,
  );
}

class DeleteRoomImageUseCase {
  const DeleteRoomImageUseCase(this._repository);
  final RoomRepository _repository;

  Future<void> call(String roomId, String imageId) =>
      _repository.deleteRoomImage(roomId, imageId);
}
