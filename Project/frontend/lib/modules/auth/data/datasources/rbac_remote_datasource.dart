import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/rbac_entities.dart';
import '../models/rbac_models.dart';

class RbacRemoteDatasource {
  const RbacRemoteDatasource(this._dioClient);

  final DioClient _dioClient;

  Future<void> updateProfile(Map<String, dynamic> payload) async {
    final res = await _dioClient.dio.patch<Map<String, dynamic>>(
      '/auth/profile',
      data: payload,
    );
    final parsed = ApiResponse<dynamic>.fromJson(res.data ?? {}, null);
    if (!parsed.status) {
      throw ServerException(message: parsed.message, errors: parsed.errors);
    }
  }

  Future<List<PermissionItem>> fetchPermissions() async {
    final res = await _dioClient.dio.get<Map<String, dynamic>>('/permissions');
    final parsed = ApiResponse<List<PermissionItem>>.fromJson(
      res.data ?? {},
      (raw) => (raw as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(RbacModels.permissionFromJson)
          .toList(),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message);
    }
    return parsed.data!;
  }

  Future<List<RbacRole>> fetchRoles() async {
    final res = await _dioClient.dio.get<Map<String, dynamic>>('/roles');
    final parsed = ApiResponse<List<RbacRole>>.fromJson(
      res.data ?? {},
      (raw) => (raw as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(RbacModels.roleFromJson)
          .toList(),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message);
    }
    return parsed.data!;
  }

  Future<List<ManagedUser>> fetchUsers() async {
    final res = await _dioClient.dio.get<Map<String, dynamic>>('/users');
    final parsed = ApiResponse<List<ManagedUser>>.fromJson(
      res.data ?? {},
      (raw) => (raw as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(RbacModels.userFromJson)
          .toList(),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message);
    }
    return parsed.data!;
  }

  Future<RbacRole> createRole({
    required String name,
    required String displayName,
    String? description,
    required List<String> permissionIds,
  }) async {
    final res = await _dioClient.dio.post<Map<String, dynamic>>(
      '/roles',
      data: {
        'name': name,
        'displayName': displayName,
        if (description != null && description.isNotEmpty)
          'description': description,
        'permissionIds': permissionIds,
      },
    );
    final parsed = ApiResponse<RbacRole>.fromJson(
      res.data ?? {},
      (raw) => RbacModels.roleFromJson(raw as Map<String, dynamic>),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data!;
  }

  Future<void> deleteRole(String roleId) async {
    await _dioClient.dio.delete<Map<String, dynamic>>('/roles/$roleId');
  }

  Future<RbacRole> updateRolePermissions({
    required String roleId,
    required List<String> permissionIds,
  }) async {
    final res = await _dioClient.dio.patch<Map<String, dynamic>>(
      '/roles/$roleId',
      data: {'permissionIds': permissionIds},
    );
    final parsed = ApiResponse<RbacRole>.fromJson(
      res.data ?? {},
      (raw) => RbacModels.roleFromJson(raw as Map<String, dynamic>),
    );
    if (!parsed.status || parsed.data == null) {
      throw ServerException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data!;
  }

  Future<void> assignRole({
    required String userId,
    required String roleId,
    String? buildingId,
  }) async {
    await _dioClient.dio.post<Map<String, dynamic>>(
      '/users/$userId/roles',
      data: {
        'roleId': roleId,
        if (buildingId != null && buildingId.isNotEmpty)
          'buildingId': buildingId,
      },
    );
  }

  Future<void> createStaff({
    required String name,
    required String email,
    required String password,
    String? phone,
    required String roleId,
    String? buildingId,
  }) async {
    await _dioClient.dio.post<Map<String, dynamic>>(
      '/staff',
      data: {
        'name': name,
        'email': email,
        'password': password,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        'roleId': roleId,
        if (buildingId != null && buildingId.isNotEmpty)
          'buildingId': buildingId,
      },
    );
  }
}
