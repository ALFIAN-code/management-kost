import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/building.dart';
import '../models/building_model.dart';

class BuildingRemoteDatasource {
  const BuildingRemoteDatasource(this._dioClient);

  final DioClient _dioClient;

  Future<List<BuildingEntity>> fetchBuildings() async {
    final res = await _dioClient.dio.get<Map<String, dynamic>>('/buildings');
    final parsed = ApiResponse<List<BuildingEntity>>.fromJson(
      res.data ?? {},
      (raw) => (raw as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(BuildingModel.entityFromJson)
          .toList(),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message);
    }
    return parsed.data!;
  }

  Future<List<BuildingCatalogItem>> fetchCatalog() async {
    final res = await _dioClient.dio.get<Map<String, dynamic>>(
      '/buildings/catalog',
    );
    final parsed = ApiResponse<List<BuildingCatalogItem>>.fromJson(
      res.data ?? {},
      (raw) => (raw as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(BuildingModel.catalogFromJson)
          .toList(),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message);
    }
    return parsed.data!;
  }

  Future<BuildingEntity> createBuilding({
    required String code,
    required String name,
    required String address,
  }) async {
    final res = await _dioClient.dio.post<Map<String, dynamic>>(
      '/buildings',
      data: {'code': code, 'name': name, 'address': address},
    );
    final parsed = ApiResponse<BuildingEntity>.fromJson(
      res.data ?? {},
      (raw) => BuildingModel.entityFromJson(raw as Map<String, dynamic>),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data!;
  }

  Future<BuildingEntity> updateBuilding({
    required String id,
    String? code,
    String? name,
    String? address,
  }) async {
    final res = await _dioClient.dio.patch<Map<String, dynamic>>(
      '/buildings/$id',
      data: {'code': ?code, 'name': ?name, 'address': ?address},
    );
    final parsed = ApiResponse<BuildingEntity>.fromJson(
      res.data ?? {},
      (raw) => BuildingModel.entityFromJson(raw as Map<String, dynamic>),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data!;
  }

  Future<BuildingSettingsEntity> fetchSettings(String buildingId) async {
    final res = await _dioClient.dio.get<Map<String, dynamic>>(
      '/buildings/$buildingId/settings',
    );
    final parsed = ApiResponse<BuildingSettingsEntity>.fromJson(
      res.data ?? {},
      (raw) => BuildingModel.settingsFromJson(raw as Map<String, dynamic>),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message);
    }
    return parsed.data!;
  }

  Future<BuildingSettingsEntity> updateSettings(
    String buildingId,
    Map<String, dynamic> payload,
  ) async {
    final res = await _dioClient.dio.patch<Map<String, dynamic>>(
      '/buildings/$buildingId/settings',
      data: payload,
    );
    final parsed = ApiResponse<BuildingSettingsEntity>.fromJson(
      res.data ?? {},
      (raw) => BuildingModel.settingsFromJson(raw as Map<String, dynamic>),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data!;
  }
}
