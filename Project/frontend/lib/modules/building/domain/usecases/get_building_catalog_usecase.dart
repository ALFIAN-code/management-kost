import '../entities/building.dart';
import '../repositories/building_repository.dart';

class GetBuildingCatalogUseCase {
  const GetBuildingCatalogUseCase(this._repository);

  final BuildingRepository _repository;

  Future<List<BuildingCatalogItem>> call() => _repository.getCatalog();
}
