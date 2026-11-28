import '../../domain/entities/building.dart';
import '../../domain/repositories/building_repository.dart';
import '../datasources/building_remote_datasource.dart';

class BuildingRepositoryImpl implements BuildingRepository {
  const BuildingRepositoryImpl(this._remoteDatasource);

  final BuildingRemoteDatasource _remoteDatasource;

  @override
  Future<List<BuildingEntity>> getBuildings() =>
      _remoteDatasource.fetchBuildings();

  @override
  Future<List<BuildingCatalogItem>> getCatalog() =>
      _remoteDatasource.fetchCatalog();

  @override
  Future<BuildingEntity> createBuilding({
    required String code,
    required String name,
    required String address,
  }) => _remoteDatasource.createBuilding(
    code: code,
    name: name,
    address: address,
  );

  @override
  Future<BuildingEntity> updateBuilding({
    required String id,
    String? code,
    String? name,
    String? address,
  }) => _remoteDatasource.updateBuilding(
    id: id,
    code: code,
    name: name,
    address: address,
  );

  @override
  Future<BuildingSettingsEntity> getSettings(String buildingId) =>
      _remoteDatasource.fetchSettings(buildingId);

  @override
  Future<BuildingSettingsEntity> updateSettings(
    String buildingId,
    Map<String, dynamic> payload,
  ) => _remoteDatasource.updateSettings(buildingId, payload);
}
