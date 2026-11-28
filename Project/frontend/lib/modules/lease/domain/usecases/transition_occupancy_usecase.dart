import '../entities/occupancy.dart';
import '../repositories/lease_repository.dart';

enum OccupancyTransitionAction { approve, reject, checkIn, checkOut, cancel }

class TransitionOccupancyUseCase {
  const TransitionOccupancyUseCase(this._repository);

  final LeaseRepository _repository;

  Future<OccupancyEntity> call(String id, OccupancyTransitionAction action) {
    return switch (action) {
      OccupancyTransitionAction.approve => _repository.approveOccupancy(id),
      OccupancyTransitionAction.reject => _repository.rejectOccupancy(id),
      OccupancyTransitionAction.checkIn => _repository.checkInOccupancy(id),
      OccupancyTransitionAction.checkOut => _repository.checkOutOccupancy(id),
      OccupancyTransitionAction.cancel => _repository.cancelOccupancy(id),
    };
  }
}
