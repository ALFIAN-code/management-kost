import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/occupancy.dart';
import '../models/occupancy_model.dart';

class LeaseRemoteDatasource {
  const LeaseRemoteDatasource(this._dioClient);

  final DioClient _dioClient;

  Future<OccupancyDashboardData> fetchDashboard() async {
    final res = await _dioClient.dio.get<Map<String, dynamic>>(
      '/occupancy-dashboard',
    );
    final parsed = ApiResponse<OccupancyDashboardData>.fromJson(
      res.data ?? {},
      (raw) => OccupancyModel.dashboardFromJson(raw as Map<String, dynamic>),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message);
    }
    return parsed.data!;
  }

  Future<List<OccupancyEntity>> fetchOccupancies({String? status}) async {
    final res = await _dioClient.dio.get<Map<String, dynamic>>(
      '/occupancies',
      queryParameters: {
        'limit': 100,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    final parsed = ApiResponse<List<OccupancyEntity>>.fromJson(
      res.data ?? {},
      (raw) => (raw as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(OccupancyModel.fromJson)
          .toList(),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message);
    }
    return parsed.data!;
  }

  Future<List<OccupancyEntity>> fetchMyOccupancies() async {
    final res = await _dioClient.dio.get<Map<String, dynamic>>(
      '/occupancies/my',
    );
    final parsed = ApiResponse<List<OccupancyEntity>>.fromJson(
      res.data ?? {},
      (raw) => (raw as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(OccupancyModel.fromJson)
          .toList(),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message);
    }
    return parsed.data!;
  }

  Future<OccupancyEntity> createOccupancy({
    String? buildingId,
    required String roomId,
    required String startDate,
    required int durationMonths,
    String? primaryUserId,
  }) async {
    final res = await _dioClient.dio.post<Map<String, dynamic>>(
      '/occupancies',
      data: {
        if (buildingId != null && buildingId.isNotEmpty)
          'buildingId': buildingId,
        'roomId': roomId,
        'startDate': startDate,
        'durationMonths': durationMonths,
        if (primaryUserId != null && primaryUserId.isNotEmpty)
          'primaryUserId': primaryUserId,
      },
    );
    final parsed = ApiResponse<OccupancyEntity>.fromJson(
      res.data ?? {},
      (raw) => OccupancyModel.fromJson(raw as Map<String, dynamic>),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data!;
  }

  Future<OccupancyEntity> postTransition(String id, String actionPath) async {
    final res = await _dioClient.dio.post<Map<String, dynamic>>(
      '/occupancies/$id/$actionPath',
    );
    final parsed = ApiResponse<OccupancyEntity>.fromJson(
      res.data ?? {},
      (raw) => OccupancyModel.fromJson(raw as Map<String, dynamic>),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data!;
  }
}
