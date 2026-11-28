import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/handle_oidc_callback_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/start_oidc_login_usecase.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required GetCurrentUserUseCase getCurrentUser,
    required StartOidcLoginUseCase startOidcLogin,
    required HandleOidcCallbackUseCase handleOidcCallback,
    required LogoutUseCase logout,
  }) : _getCurrentUser = getCurrentUser,
       _startOidcLogin = startOidcLogin,
       _handleOidcCallback = handleOidcCallback,
       _logout = logout,
       super(const AuthState()) {
    on<AuthSessionChecked>(_onSessionChecked);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthCallbackReceived>(_onCallbackReceived);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  final GetCurrentUserUseCase _getCurrentUser;
  final StartOidcLoginUseCase _startOidcLogin;
  final HandleOidcCallbackUseCase _handleOidcCallback;
  final LogoutUseCase _logout;

  Future<void> _onSessionChecked(
    AuthSessionChecked event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    final user = await _getCurrentUser();
    if (user != null) {
      emit(state.copyWith(status: AuthStatus.authenticated, user: user));
    } else {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _startOidcLogin();
  }

  Future<void> _onCallbackReceived(
    AuthCallbackReceived event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final user = await _handleOidcCallback(event.code);
      emit(state.copyWith(status: AuthStatus.authenticated, user: user));
    } catch (err) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: err.toString(),
        ),
      );
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _logout();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }
}
