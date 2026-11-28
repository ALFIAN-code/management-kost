import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import '../../modules/auth/presentation/pages/login_page.dart';
import '../../modules/auth/presentation/pages/oidc_callback_page.dart';
import '../../modules/auth/presentation/pages/profile_page.dart';
import '../../modules/auth/presentation/pages/rbac_page.dart';
import '../../modules/building/presentation/pages/buildings_page.dart';
import '../../modules/lease/presentation/pages/dashboard_home_page.dart';
import '../../modules/lease/presentation/pages/occupancies_page.dart';
import '../../modules/room/presentation/pages/room_detail_page.dart';
import '../../modules/room/presentation/pages/room_form_page.dart';
import '../../modules/room/presentation/pages/rooms_page.dart';
import '../../modules/shared/presentation/pages/app_layout_page.dart';

part 'app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: LoginRoute.page, path: '/login'),
    AutoRoute(page: OidcCallbackRoute.page, path: '/auth/callback'),
    AutoRoute(
      page: AppLayoutRoute.page,
      path: '/',
      initial: true,
      children: [
        CustomRoute(
          page: DashboardHomeRoute.page,
          path: '',
          initial: true,
          transitionsBuilder: TransitionsBuilders.fadeIn,
          duration: const Duration(milliseconds: 140),
        ),
        CustomRoute(
          page: RoomsRoute.page,
          path: 'rooms',
          transitionsBuilder: TransitionsBuilders.fadeIn,
          duration: const Duration(milliseconds: 140),
        ),
        CustomRoute(
          page: RoomFormRoute.page,
          path: 'rooms/add',
          transitionsBuilder: TransitionsBuilders.fadeIn,
          duration: const Duration(milliseconds: 140),
        ),
        CustomRoute(
          page: RoomEditRoute.page,
          path: 'rooms/:id/edit',
          transitionsBuilder: TransitionsBuilders.fadeIn,
          duration: const Duration(milliseconds: 140),
        ),
        CustomRoute(
          page: RoomDetailRoute.page,
          path: 'rooms/:id',
          transitionsBuilder: TransitionsBuilders.fadeIn,
          duration: const Duration(milliseconds: 140),
        ),
        CustomRoute(
          page: OccupanciesRoute.page,
          path: 'occupancies',
          transitionsBuilder: TransitionsBuilders.fadeIn,
          duration: const Duration(milliseconds: 140),
        ),
        CustomRoute(
          page: BuildingsRoute.page,
          path: 'buildings',
          transitionsBuilder: TransitionsBuilders.fadeIn,
          duration: const Duration(milliseconds: 140),
        ),
        CustomRoute(
          page: RbacRoute.page,
          path: 'rbac',
          transitionsBuilder: TransitionsBuilders.fadeIn,
          duration: const Duration(milliseconds: 140),
        ),
        CustomRoute(
          page: ProfileRoute.page,
          path: 'profile',
          transitionsBuilder: TransitionsBuilders.fadeIn,
          duration: const Duration(milliseconds: 140),
        ),
      ],
    ),
  ];
}
