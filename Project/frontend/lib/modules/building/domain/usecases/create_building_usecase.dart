import '../entities/building.dart';
import '../repositories/building_repository.dart';

class CreateBuildingUseCase {
  const CreateBuildingUseCase(this._repository);

  final BuildingRepository _repository;

  Future<BuildingEntity> call({
    required String code,
    required String name,
    required String address,
  }) => _repository.createBuilding(code: code, name: name, address: address);
}
