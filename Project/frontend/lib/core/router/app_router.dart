import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import '../../modules/auth/presentation/pages/login_page.dart';
import '../../modules/auth/presentation/pages/oidc_callback_page.dart';
import '../../modules/auth/presentation/pages/profile_page.dart';
import '../../modules/auth/presentation/pages/rbac_page.dart';
import '../../modules/building/presentation/pages/buildings_page.dart';
import '../../modules/lease/presentation/pages/catalog_booking_page.dart';
import '../../modules/lease/presentation/pages/dashboard_home_page.dart';
import '../../modules/lease/presentation/pages/occupancies_page.dart';
import '../../modules/room/presentation/pages/rooms_page.dart';

part 'app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: LoginRoute.page, path: '/login', initial: true),
    AutoRoute(page: OidcCallbackRoute.page, path: '/auth/callback'),
    AutoRoute(page: DashboardHomeRoute.page, path: '/'),
    AutoRoute(page: BuildingsRoute.page, path: '/buildings'),
    AutoRoute(page: RoomsRoute.page, path: '/rooms'),
    AutoRoute(page: OccupanciesRoute.page, path: '/occupancies'),
    AutoRoute(page: CatalogBookingRoute.page, path: '/catalog'),
    AutoRoute(page: RbacRoute.page, path: '/rbac'),
    AutoRoute(page: ProfileRoute.page, path: '/profile'),
  ];
}
