import '../repositories/rbac_repository.dart';

class CreateStaffUseCase {
  const CreateStaffUseCase(this._repository);

  final RbacRepository _repository;

  Future<void> call({
    required String name,
    required String email,
    required String password,
    String? phone,
    required String roleId,
    String? buildingId,
  }) => _repository.createStaff(
    name: name,
    email: email,
    password: password,
    phone: phone,
    roleId: roleId,
    buildingId: buildingId,
  );
}
