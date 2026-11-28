import '../entities/rbac_entities.dart';

abstract class RbacRepository {
  Future<void> updateProfile(Map<String, dynamic> payload);
  Future<List<PermissionItem>> getPermissions();
  Future<List<RbacRole>> getRoles();
  Future<List<ManagedUser>> getUsers();
  Future<RbacRole> createRole({
    required String name,
    required String displayName,
    String? description,
    required List<String> permissionIds,
  });
  Future<void> deleteRole(String roleId);
  Future<RbacRole> updateRolePermissions({
    required String roleId,
    required List<String> permissionIds,
  }) => throw UnimplementedError();
  Future<void> assignRole({
    required String userId,
    required String roleId,
    String? buildingId,
  });
  Future<void> createStaff({
    required String name,
    required String email,
    required String password,
    String? phone,
    required String roleId,
    String? buildingId,
  });
}
