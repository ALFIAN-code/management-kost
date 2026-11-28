import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/room.dart';
import '../models/room_model.dart';

class RoomRemoteDatasource {
  const RoomRemoteDatasource(this._dioClient);

  final DioClient _dioClient;

  Future<List<RoomTypeEntity>> fetchRoomTypes() async {
    final res = await _dioClient.dio.get<Map<String, dynamic>>('/room-types');
    final parsed = ApiResponse<List<RoomTypeEntity>>.fromJson(
      res.data ?? {},
      (raw) => (raw as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(RoomModel.roomTypeFromJson)
          .toList(),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message);
    }
    return parsed.data!;
  }

  Future<RoomTypeEntity> createRoomType({
    required String name,
    required List<String> facilities,
  }) async {
    final res = await _dioClient.dio.post<Map<String, dynamic>>(
      '/room-types',
      data: {'name': name, 'facilities': facilities},
    );
    final parsed = ApiResponse<RoomTypeEntity>.fromJson(
      res.data ?? {},
      (raw) => RoomModel.roomTypeFromJson(raw as Map<String, dynamic>),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data!;
  }

  Future<List<RoomEntity>> fetchRooms({
    int? floor,
    String? physicalStatus,
    String? query,
  }) async {
    final res = await _dioClient.dio.get<Map<String, dynamic>>(
      '/rooms',
      queryParameters: {
        'limit': 100,
        'floor': ?floor,
        if (physicalStatus != null && physicalStatus.isNotEmpty)
          'physicalStatus': physicalStatus,
        if (query != null && query.isNotEmpty) 'q': query,
      },
    );
    final parsed = ApiResponse<List<RoomEntity>>.fromJson(
      res.data ?? {},
      (raw) => (raw as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(RoomModel.roomFromJson)
          .toList(),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message);
    }
    return parsed.data!;
  }

  Future<RoomEntity> createRoom({
    required String roomTypeId,
    required String roomNumber,
    required int floor,
    required int capacity,
    required String basePrice,
    String? description,
  }) async {
    final res = await _dioClient.dio.post<Map<String, dynamic>>(
      '/rooms',
      data: {
        'roomTypeId': roomTypeId,
        'roomNumber': roomNumber,
        'floor': floor,
        'capacity': capacity,
        'basePrice': basePrice,
        if (description != null && description.isNotEmpty)
          'description': description,
      },
    );
    final parsed = ApiResponse<RoomEntity>.fromJson(
      res.data ?? {},
      (raw) => RoomModel.roomFromJson(raw as Map<String, dynamic>),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data!;
  }

  Future<RoomEntity> updateRoomStatus(
    String roomId,
    String physicalStatus,
  ) async {
    final res = await _dioClient.dio.patch<Map<String, dynamic>>(
      '/rooms/$roomId',
      data: {'physicalStatus': physicalStatus},
    );
    final parsed = ApiResponse<RoomEntity>.fromJson(
      res.data ?? {},
      (raw) => RoomModel.roomFromJson(raw as Map<String, dynamic>),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data!;
  }

  Future<List<RoomEntity>> fetchPublicCatalog(String buildingId) async {
    final res = await _dioClient.dio.get<Map<String, dynamic>>(
      '/rooms/catalog',
      queryParameters: {'buildingId': buildingId},
    );
    final parsed = ApiResponse<List<RoomEntity>>.fromJson(
      res.data ?? {},
      (raw) => (raw as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(RoomModel.roomFromJson)
          .toList(),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message);
    }
    return parsed.data!;
  }
}
