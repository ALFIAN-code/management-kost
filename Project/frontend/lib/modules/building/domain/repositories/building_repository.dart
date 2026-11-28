import '../entities/building.dart';

abstract class BuildingRepository {
  Future<List<BuildingEntity>> getBuildings();
  Future<List<BuildingCatalogItem>> getCatalog();
  Future<BuildingEntity> createBuilding({
    required String code,
    required String name,
    required String address,
  });
  Future<BuildingSettingsEntity> getSettings(String buildingId);
  Future<BuildingSettingsEntity> updateSettings(
    String buildingId,
    Map<String, dynamic> payload,
  );
}
