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
  int startCalls = 0;

  @override
  Future<AuthUser> handleOidcCallback(String code) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<void> startOidcLogin() async {
    startCalls++;
  }
}

void main() {
  testWidgets(
    'LoginPage desktop menampilkan panel amber KostFlow, ilustrasi, dan tombol SSO',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final repo = _FakeAuthRepository();
      final bloc = AuthBloc(
        getCurrentUser: GetCurrentUserUseCase(repo),
        startOidcLogin: StartOidcLoginUseCase(repo),
        handleOidcCallback: HandleOidcCallbackUseCase(repo),
        logout: LogoutUseCase(repo),
      );
      addTearDown(bloc.close);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(value: bloc, child: const LoginPage()),
        ),
      );

      expect(find.text('KostFlow'), findsOneWidget);
      expect(
        find.text('Urus kost jadi ringkas,\nuntuk pemilik dan\npenghuni.'),
        findsOneWidget,
      );
      expect(find.text('Selamat datang'), findsOneWidget);
      expect(find.text('Masuk dengan SSO'), findsOneWidget);

      await tester.tap(find.text('Masuk dengan SSO'));
      await tester.pump();
      expect(repo.startCalls, 1);
    },
  );

  testWidgets('LoginPage mobile (390x844) tampil responsif tanpa overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final repo = _FakeAuthRepository();
    final bloc = AuthBloc(
      getCurrentUser: GetCurrentUserUseCase(repo),
      startOidcLogin: StartOidcLoginUseCase(repo),
      handleOidcCallback: HandleOidcCallbackUseCase(repo),
      logout: LogoutUseCase(repo),
    );
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: bloc, child: const LoginPage()),
      ),
    );

    expect(find.text('KostFlow'), findsOneWidget);
    expect(find.text('Selamat datang'), findsOneWidget);
    expect(find.text('Masuk dengan SSO'), findsOneWidget);

    await tester.tap(find.text('Masuk dengan SSO'));
    await tester.pump();
    expect(repo.startCalls, 1);
  });
}
