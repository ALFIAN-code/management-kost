import 'package:get_it/get_it.dart';
import '../../modules/auth/data/datasources/auth_remote_datasource.dart';
import '../../modules/auth/data/repositories/auth_repository_impl.dart';
import '../../modules/auth/domain/repositories/auth_repository.dart';
import '../../modules/auth/domain/usecases/get_current_user_usecase.dart';
import '../../modules/auth/domain/usecases/handle_oidc_callback_usecase.dart';
import '../../modules/auth/domain/usecases/logout_usecase.dart';
import '../../modules/auth/domain/usecases/start_oidc_login_usecase.dart';
import '../../modules/auth/presentation/bloc/auth_bloc.dart';
import '../auth/oidc_service.dart';
import '../network/dio_client.dart';
import '../network/token_storage.dart';

final sl = GetIt.instance;

void configureDependencies() {
  if (sl.isRegistered<TokenStorage>()) {
    return;
  }

  sl.registerLazySingleton<TokenStorage>(createPlatformTokenStorage);
  sl.registerLazySingleton<DioClient>(() => DioClient(sl<TokenStorage>()));
  sl.registerLazySingleton<OidcService>(
    () => OidcService(tokenStorage: sl<TokenStorage>()),
  );

  sl.registerLazySingleton<AuthRemoteDatasource>(
    () => AuthRemoteDatasource(sl<DioClient>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDatasource: sl<AuthRemoteDatasource>(),
      oidcService: sl<OidcService>(),
      tokenStorage: sl<TokenStorage>(),
    ),
  );

  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => StartOidcLoginUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(
    () => HandleOidcCallbackUseCase(sl<AuthRepository>()),
  );
  sl.registerLazySingleton(() => LogoutUseCase(sl<AuthRepository>()));

  sl.registerFactory(
    () => AuthBloc(
      getCurrentUser: sl<GetCurrentUserUseCase>(),
      startOidcLogin: sl<StartOidcLoginUseCase>(),
      handleOidcCallback: sl<HandleOidcCallbackUseCase>(),
      logout: sl<LogoutUseCase>(),
    ),
  );
}
