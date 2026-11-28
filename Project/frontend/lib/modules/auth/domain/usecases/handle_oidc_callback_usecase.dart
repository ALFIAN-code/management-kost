import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class HandleOidcCallbackUseCase {
  const HandleOidcCallbackUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthUser> call(String code) => _repository.handleOidcCallback(code);
}
