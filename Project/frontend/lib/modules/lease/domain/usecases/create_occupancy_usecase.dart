import '../entities/occupancy.dart';
import '../repositories/lease_repository.dart';

class CreateOccupancyUseCase {
  const CreateOccupancyUseCase(this._repository);

  final LeaseRepository _repository;

  Future<OccupancyEntity> call({
    String? buildingId,
    required String roomId,
    required String startDate,
    required int durationMonths,
    String? primaryUserId,
  }) => _repository.createOccupancy(
    buildingId: buildingId,
    roomId: roomId,
    startDate: startDate,
    durationMonths: durationMonths,
    primaryUserId: primaryUserId,
  );
}
