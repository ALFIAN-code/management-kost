import '../entities/occupancy.dart';

abstract class LeaseRepository {
  Future<OccupancyDashboardData> getDashboard();
  Future<List<OccupancyEntity>> getOccupancies({String? status});
  Future<List<OccupancyEntity>> getMyOccupancies();
  Future<OccupancyEntity> createOccupancy({
    String? buildingId,
    required String roomId,
    required String startDate,
    required int durationMonths,
    String? primaryUserId,
  });
  Future<OccupancyEntity> approveOccupancy(String id);
  Future<OccupancyEntity> rejectOccupancy(String id);
  Future<OccupancyEntity> checkInOccupancy(String id);
  Future<OccupancyEntity> checkOutOccupancy(String id);
  Future<OccupancyEntity> cancelOccupancy(String id);
}
