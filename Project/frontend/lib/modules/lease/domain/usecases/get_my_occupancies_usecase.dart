import '../entities/occupancy.dart';
import '../repositories/lease_repository.dart';

class GetMyOccupanciesUseCase {
  const GetMyOccupanciesUseCase(this._repository);

  final LeaseRepository _repository;

  Future<List<OccupancyEntity>> call() => _repository.getMyOccupancies();
}
