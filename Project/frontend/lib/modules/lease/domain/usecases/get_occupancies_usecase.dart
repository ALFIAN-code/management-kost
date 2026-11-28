import '../entities/occupancy.dart';
import '../repositories/lease_repository.dart';

class GetOccupanciesUseCase {
  const GetOccupanciesUseCase(this._repository);

  final LeaseRepository _repository;

  Future<List<OccupancyEntity>> call({String? status}) =>
      _repository.getOccupancies(status: status);
}
