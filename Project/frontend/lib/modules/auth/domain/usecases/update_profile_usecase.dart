import '../repositories/rbac_repository.dart';

class UpdateProfileUseCase {
  const UpdateProfileUseCase(this._repository);

  final RbacRepository _repository;

  Future<void> call(Map<String, dynamic> payload) =>
      _repository.updateProfile(payload);
}
