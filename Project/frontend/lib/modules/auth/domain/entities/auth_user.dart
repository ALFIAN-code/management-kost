import 'package:equatable/equatable.dart';

class UserRoleSummary extends Equatable {
  const UserRoleSummary({required this.roleName, this.buildingId});

  final String roleName;
  final String? buildingId;

  @override
  List<Object?> get props => [roleName, buildingId];
}

class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.keycloakSub,
    required this.email,
    required this.name,
    required this.isOwner,
    required this.roles,
    required this.accessibleBuildingIds,
  });

  final String id;
  final String keycloakSub;
  final String email;
  final String name;
  final bool isOwner;
  final List<UserRoleSummary> roles;
  final List<String> accessibleBuildingIds;

  String get primaryRoleLabel {
    if (isOwner) return 'Pemilik Kost';
    if (roles.any((r) => r.roleName == 'admin')) return 'Pengelola Gedung';
    if (roles.any((r) => r.roleName == 'resident')) return 'Penghuni';
    return 'Pengguna Terdaftar';
  }

  @override
  List<Object?> get props => [
    id,
    keycloakSub,
    email,
    name,
    isOwner,
    roles,
    accessibleBuildingIds,
  ];
}
