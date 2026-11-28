import '../entities/occupancy.dart';
import '../repositories/lease_repository.dart';

class GetOccupancyDashboardUseCase {
  const GetOccupancyDashboardUseCase(this._repository);

  final LeaseRepository _repository;

  Future<OccupancyDashboardData> call() => _repository.getDashboard();
}
