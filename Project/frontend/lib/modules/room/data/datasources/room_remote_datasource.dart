import 'dart:typed_data';
import 'package:dio/dio.dart';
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

  Future<RoomTypeEntity> updateRoomType({
    required String id,
    required String name,
    required List<String> facilities,
  }) async {
    final res = await _dioClient.dio.patch<Map<String, dynamic>>(
      '/room-types/$id',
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

  Future<void> deleteRoomType(String id) async {
    await _dioClient.dio.delete<Map<String, dynamic>>('/room-types/$id');
  }

  Future<List<RoomEntity>> fetchRooms({
    int? floor,
    String? roomTypeId,
    String? physicalStatus,
    String? query,
  }) async {
    final res = await _dioClient.dio.get<Map<String, dynamic>>(
      '/rooms',
      queryParameters: {
        'limit': 100,
        'floor': ?floor,
        if (roomTypeId != null && roomTypeId.isNotEmpty)
          'roomTypeId': roomTypeId,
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

  Future<RoomEntity> fetchRoomById(String roomId) async {
    final res = await _dioClient.dio.get<Map<String, dynamic>>(
      '/rooms/$roomId',
    );
    final parsed = ApiResponse<RoomEntity>.fromJson(
      res.data ?? {},
      (raw) => RoomModel.roomFromJson(raw as Map<String, dynamic>),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message);
    }
    return parsed.data!;
  }

  Future<RoomEntity> fetchCatalogRoomById(
    String roomId,
    String buildingId,
  ) async {
    final res = await _dioClient.dio.get<Map<String, dynamic>>(
      '/rooms/catalog/$roomId',
      queryParameters: {'buildingId': buildingId},
    );
    final parsed = ApiResponse<RoomEntity>.fromJson(
      res.data ?? {},
      (raw) => RoomModel.roomFromJson(raw as Map<String, dynamic>),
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

  Future<List<RoomEntity>> batchCreateRooms({
    required String roomTypeId,
    required String prefix,
    required int startNumber,
    required int count,
    required int floor,
    required int capacity,
    required String basePrice,
    String? description,
  }) async {
    final res = await _dioClient.dio.post<Map<String, dynamic>>(
      '/rooms/batch',
      data: {
        'roomTypeId': roomTypeId,
        'prefix': prefix,
        'startNumber': startNumber,
        'count': count,
        'floor': floor,
        'capacity': capacity,
        'basePrice': basePrice,
        if (description != null && description.isNotEmpty)
          'description': description,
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
      throw ServerException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data!;
  }

  Future<RoomEntity> updateRoom({
    required String roomId,
    String? roomTypeId,
    String? roomNumber,
    int? floor,
    int? capacity,
    String? basePrice,
    String? physicalStatus,
    String? description,
  }) async {
    final res = await _dioClient.dio.patch<Map<String, dynamic>>(
      '/rooms/$roomId',
      data: {
        'roomTypeId': ?roomTypeId,
        'roomNumber': ?roomNumber,
        'floor': ?floor,
        'capacity': ?capacity,
        'basePrice': ?basePrice,
        'physicalStatus': ?physicalStatus,
        'description': ?description,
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

  Future<RoomEntity> updateRoomStatus(String roomId, String physicalStatus) =>
      updateRoom(roomId: roomId, physicalStatus: physicalStatus);

  Future<void> deleteRoom(String roomId) async {
    await _dioClient.dio.delete<Map<String, dynamic>>('/rooms/$roomId');
  }

  Future<RoomImageEntity> uploadRoomImage({
    required String roomId,
    required Uint8List bytes,
    required String filename,
    bool isPrimary = false,
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
      'isPrimary': isPrimary.toString(),
    });
    final res = await _dioClient.dio.post<Map<String, dynamic>>(
      '/rooms/$roomId/images/upload',
      data: formData,
    );
    final parsed = ApiResponse<RoomImageEntity>.fromJson(
      res.data ?? {},
      (raw) => RoomModel.imageFromJson(raw as Map<String, dynamic>),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data!;
  }

  Future<void> deleteRoomImage(String roomId, String imageId) async {
    await _dioClient.dio.delete<Map<String, dynamic>>(
      '/rooms/$roomId/images/$imageId',
    );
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
