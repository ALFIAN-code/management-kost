import '../entities/room.dart';
import '../repositories/room_repository.dart';

class GetRoomsUseCase {
  const GetRoomsUseCase(this._repository);

  final RoomRepository _repository;

  Future<List<RoomEntity>> call({
    int? floor,
    String? roomTypeId,
    String? physicalStatus,
    String? query,
  }) => _repository.getRooms(
    floor: floor,
    roomTypeId: roomTypeId,
    physicalStatus: physicalStatus,
    query: query,
  );
}
