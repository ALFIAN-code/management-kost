// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [AppLayoutPage]
class AppLayoutRoute extends PageRouteInfo<void> {
  const AppLayoutRoute({List<PageRouteInfo>? children})
    : super(AppLayoutRoute.name, initialChildren: children);

  static const String name = 'AppLayoutRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AppLayoutPage();
    },
  );
}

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
/// [RoomDetailPage]
class RoomDetailRoute extends PageRouteInfo<RoomDetailRouteArgs> {
  RoomDetailRoute({
    Key? key,
    required String roomId,
    String? buildingId,
    List<PageRouteInfo>? children,
  }) : super(
         RoomDetailRoute.name,
         args: RoomDetailRouteArgs(
           key: key,
           roomId: roomId,
           buildingId: buildingId,
         ),
         rawPathParams: {'id': roomId},
         rawQueryParams: {'buildingId': buildingId},
         initialChildren: children,
       );

  static const String name = 'RoomDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final queryParams = data.queryParams;
      final args = data.argsAs<RoomDetailRouteArgs>(
        orElse: () => RoomDetailRouteArgs(
          roomId: pathParams.getString('id'),
          buildingId: queryParams.optString('buildingId'),
        ),
      );
      return RoomDetailPage(
        key: args.key,
        roomId: args.roomId,
        buildingId: args.buildingId,
      );
    },
  );
}

class RoomDetailRouteArgs {
  const RoomDetailRouteArgs({this.key, required this.roomId, this.buildingId});

  final Key? key;

  final String roomId;

  final String? buildingId;

  @override
  String toString() {
    return 'RoomDetailRouteArgs{key: $key, roomId: $roomId, buildingId: $buildingId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! RoomDetailRouteArgs) return false;
    return key == other.key &&
        roomId == other.roomId &&
        buildingId == other.buildingId;
  }

  @override
  int get hashCode => key.hashCode ^ roomId.hashCode ^ buildingId.hashCode;
}

/// generated route for
/// [RoomEditPage]
class RoomEditRoute extends PageRouteInfo<RoomEditRouteArgs> {
  RoomEditRoute({
    Key? key,
    required String roomId,
    List<PageRouteInfo>? children,
  }) : super(
         RoomEditRoute.name,
         args: RoomEditRouteArgs(key: key, roomId: roomId),
         rawPathParams: {'id': roomId},
         initialChildren: children,
       );

  static const String name = 'RoomEditRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<RoomEditRouteArgs>(
        orElse: () => RoomEditRouteArgs(roomId: pathParams.getString('id')),
      );
      return RoomEditPage(key: args.key, roomId: args.roomId);
    },
  );
}

class RoomEditRouteArgs {
  const RoomEditRouteArgs({this.key, required this.roomId});

  final Key? key;

  final String roomId;

  @override
  String toString() {
    return 'RoomEditRouteArgs{key: $key, roomId: $roomId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! RoomEditRouteArgs) return false;
    return key == other.key && roomId == other.roomId;
  }

  @override
  int get hashCode => key.hashCode ^ roomId.hashCode;
}

/// generated route for
/// [RoomFormPage]
class RoomFormRoute extends PageRouteInfo<RoomFormRouteArgs> {
  RoomFormRoute({Key? key, String? roomId, List<PageRouteInfo>? children})
    : super(
        RoomFormRoute.name,
        args: RoomFormRouteArgs(key: key, roomId: roomId),
        initialChildren: children,
      );

  static const String name = 'RoomFormRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<RoomFormRouteArgs>(
        orElse: () => const RoomFormRouteArgs(),
      );
      return RoomFormPage(key: args.key, roomId: args.roomId);
    },
  );
}

class RoomFormRouteArgs {
  const RoomFormRouteArgs({this.key, this.roomId});

  final Key? key;

  final String? roomId;

  @override
  String toString() {
    return 'RoomFormRouteArgs{key: $key, roomId: $roomId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! RoomFormRouteArgs) return false;
    return key == other.key && roomId == other.roomId;
  }

  @override
  int get hashCode => key.hashCode ^ roomId.hashCode;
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
