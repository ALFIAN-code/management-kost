import '../repositories/auth_repository.dart';

class StartOidcLoginUseCase {
  const StartOidcLoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.startOidcLogin();
}
