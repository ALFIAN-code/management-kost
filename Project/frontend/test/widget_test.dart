import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kost_management_web/modules/auth/domain/entities/auth_user.dart';
import 'package:kost_management_web/modules/auth/domain/repositories/auth_repository.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/handle_oidc_callback_usecase.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/logout_usecase.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/start_oidc_login_usecase.dart';
import 'package:kost_management_web/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:kost_management_web/modules/auth/presentation/pages/login_page.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthUser> handleOidcCallback(String code) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<void> startOidcLogin() async {}
}

void main() {
  testWidgets('LoginPage menampilkan judul dan tombol masuk Keycloak SSO', (
    tester,
  ) async {
    final repo = _FakeAuthRepository();
    final bloc = AuthBloc(
      getCurrentUser: GetCurrentUserUseCase(repo),
      startOidcLogin: StartOidcLoginUseCase(repo),
      handleOidcCallback: HandleOidcCallbackUseCase(repo),
      logout: LogoutUseCase(repo),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: bloc, child: const LoginPage()),
      ),
    );

    expect(find.text('Sistem Manajemen Kost'), findsOneWidget);
    expect(find.text('Masuk dengan Keycloak SSO'), findsOneWidget);
  });
}
