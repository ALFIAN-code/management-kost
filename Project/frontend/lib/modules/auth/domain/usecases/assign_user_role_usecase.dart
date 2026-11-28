import '../repositories/rbac_repository.dart';

class AssignUserRoleUseCase {
  const AssignUserRoleUseCase(this._repository);

  final RbacRepository _repository;

  Future<void> call({
    required String userId,
    required String roleId,
    String? buildingId,
  }) => _repository.assignRole(
    userId: userId,
    roleId: roleId,
    buildingId: buildingId,
  );
}
