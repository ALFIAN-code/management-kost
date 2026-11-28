import '../../domain/entities/rbac_entities.dart';

class RbacModels {
  const RbacModels._();

  static PermissionItem permissionFromJson(Map<String, dynamic> json) {
    return PermissionItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      module: json['module']?.toString() ?? '',
      description: json['description']?.toString(),
    );
  }

  static RbacRole roleFromJson(Map<String, dynamic> json) {
    final rawPerms = json['permissions'] as List<dynamic>? ?? [];
    return RbacRole(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      displayName: json['displayName']?.toString() ?? '',
      isSystem: json['isSystem'] == true,
      description: json['description']?.toString(),
      permissions: rawPerms
          .whereType<Map<String, dynamic>>()
          .map(permissionFromJson)
          .toList(),
    );
  }

  static ManagedUser userFromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'] as List<dynamic>? ?? [];
    return ManagedUser(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      isActive: json['isActive'] == true,
      phone: json['phone']?.toString(),
      roles: rawRoles.whereType<Map<String, dynamic>>().map((r) {
        return UserRoleAssignment(
          id: r['id']?.toString() ?? '',
          roleId: r['roleId']?.toString() ?? '',
          roleName: r['roleName']?.toString() ?? '',
          displayName: r['displayName']?.toString() ?? '',
          buildingId: r['buildingId']?.toString(),
        );
      }).toList(),
    );
  }
}
