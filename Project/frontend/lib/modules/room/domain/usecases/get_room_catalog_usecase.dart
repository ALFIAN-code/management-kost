import '../entities/room.dart';
import '../repositories/room_repository.dart';

class GetRoomCatalogUseCase {
  const GetRoomCatalogUseCase(this._repository);

  final RoomRepository _repository;

  Future<List<RoomEntity>> call(String buildingId) =>
      _repository.getPublicCatalog(buildingId);
}
