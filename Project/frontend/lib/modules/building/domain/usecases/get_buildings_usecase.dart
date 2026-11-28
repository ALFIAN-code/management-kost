import '../entities/building.dart';
import '../repositories/building_repository.dart';

class GetBuildingsUseCase {
  const GetBuildingsUseCase(this._repository);

  final BuildingRepository _repository;

  Future<List<BuildingEntity>> call() => _repository.getBuildings();
}
