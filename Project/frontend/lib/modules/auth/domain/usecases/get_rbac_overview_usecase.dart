import '../entities/rbac_entities.dart';
import '../repositories/rbac_repository.dart';

class GetRbacOverviewUseCase {
  const GetRbacOverviewUseCase(this._repository);

  final RbacRepository _repository;

  Future<RbacOverviewData> call({bool includeUsers = true}) async {
    final permissionsFuture = _repository.getPermissions();
    final rolesFuture = _repository.getRoles();
    final usersFuture = includeUsers
        ? _repository.getUsers()
        : Future.value(<ManagedUser>[]);

    final results = await Future.wait([
      permissionsFuture,
      rolesFuture,
      usersFuture,
    ]);

    return RbacOverviewData(
      permissions: results[0] as List<PermissionItem>,
      roles: results[1] as List<RbacRole>,
      users: results[2] as List<ManagedUser>,
    );
  }
}
