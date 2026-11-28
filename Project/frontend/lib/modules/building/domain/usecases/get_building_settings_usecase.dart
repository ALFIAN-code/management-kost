import '../entities/building.dart';
import '../repositories/building_repository.dart';

class GetBuildingSettingsUseCase {
  const GetBuildingSettingsUseCase(this._repository);

  final BuildingRepository _repository;

  Future<BuildingSettingsEntity> call(String buildingId) =>
      _repository.getSettings(buildingId);
}
