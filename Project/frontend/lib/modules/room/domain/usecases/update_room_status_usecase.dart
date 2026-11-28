import '../entities/room.dart';
import '../repositories/room_repository.dart';

class UpdateRoomStatusUseCase {
  const UpdateRoomStatusUseCase(this._repository);

  final RoomRepository _repository;

  Future<RoomEntity> call(String roomId, String physicalStatus) =>
      _repository.updateRoomPhysicalStatus(roomId, physicalStatus);
}
