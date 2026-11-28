import '../../domain/entities/occupancy.dart';
import '../../domain/repositories/lease_repository.dart';
import '../datasources/lease_remote_datasource.dart';

class LeaseRepositoryImpl implements LeaseRepository {
  const LeaseRepositoryImpl(this._remoteDatasource);

  final LeaseRemoteDatasource _remoteDatasource;

  @override
  Future<OccupancyDashboardData> getDashboard() =>
      _remoteDatasource.fetchDashboard();

  @override
  Future<List<OccupancyEntity>> getOccupancies({String? status}) =>
      _remoteDatasource.fetchOccupancies(status: status);

  @override
  Future<List<OccupancyEntity>> getMyOccupancies() =>
      _remoteDatasource.fetchMyOccupancies();

  @override
  Future<OccupancyEntity> createOccupancy({
    String? buildingId,
    required String roomId,
    required String startDate,
    required int durationMonths,
    String? primaryUserId,
  }) => _remoteDatasource.createOccupancy(
    buildingId: buildingId,
    roomId: roomId,
    startDate: startDate,
    durationMonths: durationMonths,
    primaryUserId: primaryUserId,
  );

  @override
  Future<OccupancyEntity> approveOccupancy(String id) =>
      _remoteDatasource.postTransition(id, 'approve');

  @override
  Future<OccupancyEntity> rejectOccupancy(String id) =>
      _remoteDatasource.postTransition(id, 'reject');

  @override
  Future<OccupancyEntity> checkInOccupancy(String id) =>
      _remoteDatasource.postTransition(id, 'check-in');

  @override
  Future<OccupancyEntity> checkOutOccupancy(String id) =>
      _remoteDatasource.postTransition(id, 'check-out');

  @override
  Future<OccupancyEntity> cancelOccupancy(String id) =>
      _remoteDatasource.postTransition(id, 'cancel');
}
