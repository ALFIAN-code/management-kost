import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/ui_preferences.dart';
import 'modules/auth/presentation/bloc/auth_bloc.dart';
import 'modules/auth/presentation/bloc/auth_event.dart';
import 'modules/auth/presentation/bloc/auth_state.dart';
import 'modules/building/presentation/cubit/building_context_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  configureDependencies();
  runApp(KostManagementApp());
}

class KostManagementApp extends StatelessWidget {
  KostManagementApp({super.key});

  final AppRouter _appRouter = AppRouter();

  @override
  Widget build(BuildContext context) {
    final isOidcCallback =
        Uri.base.path == '/auth/callback' &&
        Uri.base.queryParameters.containsKey('code');
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final bloc = sl<AuthBloc>();
            if (!isOidcCallback) {
              bloc.add(const AuthSessionChecked());
            }
            return bloc;
          },
        ),
        BlocProvider(create: (_) => sl<BuildingContextCubit>()),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: (context, state) {
          final buildingCubit = context.read<BuildingContextCubit>();
          if (state.status == AuthStatus.authenticated) {
            buildingCubit.loadBuildings();
          } else if (state.status == AuthStatus.unauthenticated) {
            buildingCubit.clear();
            _appRouter.replaceAll([const LoginRoute()]);
          }
        },
        child: ListenableBuilder(
          listenable: UiPreferences.instance,
          builder: (context, _) {
            return MaterialApp.router(
              title: 'KostFlow — Sistem Manajemen Rumah Kost',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: UiPreferences.instance.themeMode,
              routerConfig: _appRouter.config(),
            );
          },
        ),
      ),
    );
  }
}
