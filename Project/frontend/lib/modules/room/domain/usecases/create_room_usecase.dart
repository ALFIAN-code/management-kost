import '../entities/room.dart';
import '../repositories/room_repository.dart';

class CreateRoomUseCase {
  const CreateRoomUseCase(this._repository);

  final RoomRepository _repository;

  Future<RoomEntity> call({
    required String roomTypeId,
    required String roomNumber,
    required int floor,
    required int capacity,
    required String basePrice,
    String? description,
  }) => _repository.createRoom(
    roomTypeId: roomTypeId,
    roomNumber: roomNumber,
    floor: floor,
    capacity: capacity,
    basePrice: basePrice,
    description: description,
  );
}
