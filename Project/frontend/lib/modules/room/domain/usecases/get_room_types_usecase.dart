import '../entities/room.dart';
import '../repositories/room_repository.dart';

class GetRoomTypesUseCase {
  const GetRoomTypesUseCase(this._repository);

  final RoomRepository _repository;

  Future<List<RoomTypeEntity>> call() => _repository.getRoomTypes();
}
