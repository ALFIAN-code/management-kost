// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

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
