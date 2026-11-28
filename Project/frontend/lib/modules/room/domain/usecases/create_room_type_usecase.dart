import '../entities/room.dart';
import '../repositories/room_repository.dart';

class CreateRoomTypeUseCase {
  const CreateRoomTypeUseCase(this._repository);

  final RoomRepository _repository;

  Future<RoomTypeEntity> call({
    required String name,
    required List<String> facilities,
  }) => _repository.createRoomType(name: name, facilities: facilities);
}
