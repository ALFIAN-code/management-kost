import '../../domain/entities/auth_user.dart';

class AuthUserModel {
  const AuthUserModel({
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

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    final rawRoles = (json['roles'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(
          (item) => UserRoleSummary(
            roleName: item['roleName']?.toString() ?? '',
            buildingId: item['buildingId']?.toString(),
          ),
        )
        .toList();

    final rawBuildings = (json['accessibleBuildingIds'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();

    final rawPerms = (json['permissions'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();

    final rawProfile = json['profile'];
    final profile = rawProfile is Map<String, dynamic>
        ? UserProfileData(
            nikKtp: rawProfile['nikKtp']?.toString(),
            gender: rawProfile['gender']?.toString(),
            address: rawProfile['address']?.toString(),
            emergencyContactName: rawProfile['emergencyContactName']
                ?.toString(),
            emergencyContactPhone: rawProfile['emergencyContactPhone']
                ?.toString(),
            photoUrl: rawProfile['photoUrl']?.toString(),
          )
        : null;

    return AuthUserModel(
      id: json['id']?.toString() ?? '',
      keycloakSub: json['keycloakSub']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      isOwner: json['isOwner'] == true,
      roles: rawRoles,
      accessibleBuildingIds: rawBuildings,
      phone: json['phone']?.toString(),
      profile: profile,
      permissions: rawPerms,
    );
  }

  AuthUser toEntity() {
    return AuthUser(
      id: id,
      keycloakSub: keycloakSub,
      email: email,
      name: name,
      isOwner: isOwner,
      roles: roles,
      accessibleBuildingIds: accessibleBuildingIds,
      phone: phone,
      profile: profile,
      permissions: permissions,
    );
  }
}
