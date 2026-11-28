import '../repositories/rbac_repository.dart';

class DeleteCustomRoleUseCase {
  const DeleteCustomRoleUseCase(this._repository);

  final RbacRepository _repository;

  Future<void> call(String roleId) => _repository.deleteRole(roleId);
}
