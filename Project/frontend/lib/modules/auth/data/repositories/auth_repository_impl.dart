import '../../../../core/auth/oidc_service.dart';
import '../../../../core/network/token_storage.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDatasource remoteDatasource,
    required OidcService oidcService,
    required TokenStorage tokenStorage,
  }) : _remoteDatasource = remoteDatasource,
       _oidcService = oidcService,
       _tokenStorage = tokenStorage;

  final AuthRemoteDatasource _remoteDatasource;
  final OidcService _oidcService;
  final TokenStorage _tokenStorage;

  @override
  Future<void> startOidcLogin() => _oidcService.startLogin();

  @override
  Future<AuthUser> handleOidcCallback(String code) async {
    await _oidcService.exchangeCodeForTokens(code);
    final model = await _remoteDatasource.fetchMe();
    return model.toEntity();
  }

  @override
  Future<AuthUser?> restoreSession() async {
    final token = await _tokenStorage.getAccessToken();
    if (token == null || token.isEmpty) {
      return null;
    }
    try {
      final model = await _remoteDatasource.fetchMe();
      return model.toEntity();
    } catch (_) {
      await _tokenStorage.clear();
      return null;
    }
  }

  @override
  Future<void> logout() => _oidcService.logout();
}
