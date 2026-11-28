import '../entities/room.dart';
import '../repositories/room_repository.dart';

class GetRoomsUseCase {
  const GetRoomsUseCase(this._repository);

  final RoomRepository _repository;

  Future<List<RoomEntity>> call({
    int? floor,
    String? physicalStatus,
    String? query,
  }) => _repository.getRooms(
    floor: floor,
    physicalStatus: physicalStatus,
    query: query,
  );
}
