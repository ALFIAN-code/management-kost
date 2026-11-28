import 'package:equatable/equatable.dart';

class UserRoleSummary extends Equatable {
  const UserRoleSummary({required this.roleName, this.buildingId});

  final String roleName;
  final String? buildingId;

  @override
  List<Object?> get props => [roleName, buildingId];
}

class UserProfileData extends Equatable {
  const UserProfileData({
    this.nikKtp,
    this.gender,
    this.address,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.photoUrl,
  });

  final String? nikKtp;
  final String? gender;
  final String? address;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final String? photoUrl;

  @override
  List<Object?> get props => [
    nikKtp,
    gender,
    address,
    emergencyContactName,
    emergencyContactPhone,
    photoUrl,
  ];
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
    this.phone,
    this.profile,
    this.permissions = const [],
  });

  final String id;
  final String keycloakSub;
  final String email;
  final String name;
  final bool isOwner;
  final List<UserRoleSummary> roles;
  final List<String> accessibleBuildingIds;
  final String? phone;
  final UserProfileData? profile;
  final List<String> permissions;

  bool hasPermission(String permission) {
    if (isOwner || permissions.contains('*')) return true;
    return permissions.contains(permission);
  }

  String get primaryRoleLabel {
    if (isOwner) return 'Pemilik Kost';
    if (roles.any((r) => r.roleName == 'admin')) return 'Pengelola Gedung';
    if (roles.any((r) => r.roleName == 'resident')) return 'Penghuni';
    if (roles.isNotEmpty) return roles.first.roleName;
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
    phone,
    profile,
    permissions,
  ];
}
