import '../entities/building.dart';
import '../repositories/building_repository.dart';

class CreateBuildingUseCase {
  const CreateBuildingUseCase(this.repository);

  final BuildingRepository repository;

  Future<BuildingEntity> call({
    required String code,
    required String name,
    required String address,
  }) => repository.createBuilding(code: code, name: name, address: address);
}
