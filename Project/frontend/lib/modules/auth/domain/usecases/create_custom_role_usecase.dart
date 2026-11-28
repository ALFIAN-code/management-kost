import '../entities/rbac_entities.dart';
import '../repositories/rbac_repository.dart';

class CreateCustomRoleUseCase {
  const CreateCustomRoleUseCase(this._repository);

  final RbacRepository _repository;

  Future<RbacRole> call({
    required String name,
    required String displayName,
    String? description,
    required List<String> permissionIds,
  }) => _repository.createRole(
    name: name,
    displayName: displayName,
    description: description,
    permissionIds: permissionIds,
  );
}
