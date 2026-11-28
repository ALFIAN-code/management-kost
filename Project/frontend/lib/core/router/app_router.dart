import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import '../../modules/auth/presentation/pages/dashboard_home_page.dart';
import '../../modules/auth/presentation/pages/login_page.dart';
import '../../modules/auth/presentation/pages/oidc_callback_page.dart';

part 'app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: LoginRoute.page, path: '/login', initial: true),
    AutoRoute(page: OidcCallbackRoute.page, path: '/auth/callback'),
    AutoRoute(page: DashboardHomeRoute.page, path: '/'),
  ];
}
