// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [BuildingsPage]
class BuildingsRoute extends PageRouteInfo<void> {
  const BuildingsRoute({List<PageRouteInfo>? children})
    : super(BuildingsRoute.name, initialChildren: children);

  static const String name = 'BuildingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const BuildingsPage();
    },
  );
}

/// generated route for
/// [CatalogBookingPage]
class CatalogBookingRoute extends PageRouteInfo<void> {
  const CatalogBookingRoute({List<PageRouteInfo>? children})
    : super(CatalogBookingRoute.name, initialChildren: children);

  static const String name = 'CatalogBookingRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const CatalogBookingPage();
    },
  );
}

/// generated route for
/// [DashboardHomePage]
class DashboardHomeRoute extends PageRouteInfo<void> {
  const DashboardHomeRoute({List<PageRouteInfo>? children})
    : super(DashboardHomeRoute.name, initialChildren: children);

  static const String name = 'DashboardHomeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const DashboardHomePage();
    },
  );
}

/// generated route for
/// [LoginPage]
class LoginRoute extends PageRouteInfo<void> {
  const LoginRoute({List<PageRouteInfo>? children})
    : super(LoginRoute.name, initialChildren: children);

  static const String name = 'LoginRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const LoginPage();
    },
  );
}

/// generated route for
/// [OccupanciesPage]
class OccupanciesRoute extends PageRouteInfo<void> {
  const OccupanciesRoute({List<PageRouteInfo>? children})
    : super(OccupanciesRoute.name, initialChildren: children);

  static const String name = 'OccupanciesRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const OccupanciesPage();
    },
  );
}

/// generated route for
/// [OidcCallbackPage]
class OidcCallbackRoute extends PageRouteInfo<OidcCallbackRouteArgs> {
  OidcCallbackRoute({
    Key? key,
    String? code,
    String? error,
    List<PageRouteInfo>? children,
  }) : super(
         OidcCallbackRoute.name,
         args: OidcCallbackRouteArgs(key: key, code: code, error: error),
         rawQueryParams: {'code': code, 'error': error},
         initialChildren: children,
       );

  static const String name = 'OidcCallbackRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<OidcCallbackRouteArgs>(
        orElse: () => OidcCallbackRouteArgs(
          code: queryParams.optString('code'),
          error: queryParams.optString('error'),
        ),
      );
      return OidcCallbackPage(
        key: args.key,
        code: args.code,
        error: args.error,
      );
    },
  );
}

class OidcCallbackRouteArgs {
  const OidcCallbackRouteArgs({this.key, this.code, this.error});

  final Key? key;

  final String? code;

  final String? error;

  @override
  String toString() {
    return 'OidcCallbackRouteArgs{key: $key, code: $code, error: $error}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OidcCallbackRouteArgs) return false;
    return key == other.key && code == other.code && error == other.error;
  }

  @override
  int get hashCode => key.hashCode ^ code.hashCode ^ error.hashCode;
}

/// generated route for
/// [ProfilePage]
class ProfileRoute extends PageRouteInfo<void> {
  const ProfileRoute({List<PageRouteInfo>? children})
    : super(ProfileRoute.name, initialChildren: children);

  static const String name = 'ProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ProfilePage();
    },
  );
}

/// generated route for
/// [RbacPage]
class RbacRoute extends PageRouteInfo<void> {
  const RbacRoute({List<PageRouteInfo>? children})
    : super(RbacRoute.name, initialChildren: children);

  static const String name = 'RbacRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RbacPage();
    },
  );
}

/// generated route for
/// [RoomsPage]
class RoomsRoute extends PageRouteInfo<void> {
  const RoomsRoute({List<PageRouteInfo>? children})
    : super(RoomsRoute.name, initialChildren: children);

  static const String name = 'RoomsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RoomsPage();
    },
  );
}
