import '../entities/auth_user.dart';

abstract class AuthRepository {
  Future<void> startOidcLogin();
  Future<AuthUser> handleOidcCallback(String code);
  Future<AuthUser?> restoreSession();
  Future<void> logout();
}
