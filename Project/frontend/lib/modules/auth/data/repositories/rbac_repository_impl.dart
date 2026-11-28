import '../../domain/entities/rbac_entities.dart';
import '../../domain/repositories/rbac_repository.dart';
import '../datasources/rbac_remote_datasource.dart';

class RbacRepositoryImpl implements RbacRepository {
  const RbacRepositoryImpl(this._remoteDatasource);

  final RbacRemoteDatasource _remoteDatasource;

  @override
  Future<void> updateProfile(Map<String, dynamic> payload) =>
      _remoteDatasource.updateProfile(payload);

  @override
  Future<List<PermissionItem>> getPermissions() =>
      _remoteDatasource.fetchPermissions();

  @override
  Future<List<RbacRole>> getRoles() => _remoteDatasource.fetchRoles();

  @override
  Future<List<ManagedUser>> getUsers() => _remoteDatasource.fetchUsers();

  @override
  Future<RbacRole> createRole({
    required String name,
    required String displayName,
    String? description,
    required List<String> permissionIds,
  }) => _remoteDatasource.createRole(
    name: name,
    displayName: displayName,
    description: description,
    permissionIds: permissionIds,
  );

  @override
  Future<void> deleteRole(String roleId) =>
      _remoteDatasource.deleteRole(roleId);

  @override
  Future<RbacRole> updateRolePermissions({
    required String roleId,
    required List<String> permissionIds,
  }) => _remoteDatasource.updateRolePermissions(
    roleId: roleId,
    permissionIds: permissionIds,
  );

  @override
  Future<void> assignRole({
    required String userId,
    required String roleId,
    String? buildingId,
  }) => _remoteDatasource.assignRole(
    userId: userId,
    roleId: roleId,
    buildingId: buildingId,
  );

  @override
  Future<void> createStaff({
    required String name,
    required String email,
    required String password,
    String? phone,
    required String roleId,
    String? buildingId,
  }) => _remoteDatasource.createStaff(
    name: name,
    email: email,
    password: password,
    phone: phone,
    roleId: roleId,
    buildingId: buildingId,
  );
}
