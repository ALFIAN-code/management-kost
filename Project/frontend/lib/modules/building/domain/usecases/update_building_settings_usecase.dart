import '../entities/building.dart';
import '../repositories/building_repository.dart';

class UpdateBuildingSettingsUseCase {
  const UpdateBuildingSettingsUseCase(this._repository);

  final BuildingRepository _repository;

  Future<BuildingSettingsEntity> call(
    String buildingId,
    Map<String, dynamic> payload,
  ) => _repository.updateSettings(buildingId, payload);
}
