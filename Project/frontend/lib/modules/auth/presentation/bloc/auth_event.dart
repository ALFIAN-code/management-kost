import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthSessionChecked extends AuthEvent {
  const AuthSessionChecked();
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested();
}

class AuthCallbackReceived extends AuthEvent {
  const AuthCallbackReceived(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
