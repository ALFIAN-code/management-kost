import '../../domain/entities/rbac_entities.dart';
import '../../domain/repositories/rbac_repository.dart';

class UpdateRolePermissionsUseCase {
  const UpdateRolePermissionsUseCase(this._repository);

  final RbacRepository _repository;

  Future<RbacRole> call({
    required String roleId,
    required List<String> permissionIds,
  }) => _repository.updateRolePermissions(
    roleId: roleId,
    permissionIds: permissionIds,
  );
}
