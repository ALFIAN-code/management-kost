import 'package:equatable/equatable.dart';

class PermissionItem extends Equatable {
  const PermissionItem({
    required this.id,
    required this.name,
    required this.module,
    this.description,
  });

  final String id;
  final String name;
  final String module;
  final String? description;

  @override
  List<Object?> get props => [id, name, module, description];
}

class RbacRole extends Equatable {
  const RbacRole({
    required this.id,
    required this.name,
    required this.displayName,
    required this.isSystem,
    this.description,
    this.permissions = const [],
  });

  final String id;
  final String name;
  final String displayName;
  final bool isSystem;
  final String? description;
  final List<PermissionItem> permissions;

  @override
  List<Object?> get props => [
    id,
    name,
    displayName,
    isSystem,
    description,
    permissions,
  ];
}

class UserRoleAssignment extends Equatable {
  const UserRoleAssignment({
    required this.id,
    required this.roleId,
    required this.roleName,
    required this.displayName,
    this.buildingId,
  });

  final String id;
  final String roleId;
  final String roleName;
  final String displayName;
  final String? buildingId;

  @override
  List<Object?> get props => [id, roleId, roleName, displayName, buildingId];
}

class ManagedUser extends Equatable {
  const ManagedUser({
    required this.id,
    required this.name,
    required this.email,
    required this.isActive,
    this.phone,
    this.roles = const [],
  });

  final String id;
  final String name;
  final String email;
  final bool isActive;
  final String? phone;
  final List<UserRoleAssignment> roles;

  @override
  List<Object?> get props => [id, name, email, isActive, phone, roles];
}

class RbacOverviewData extends Equatable {
  const RbacOverviewData({
    required this.permissions,
    required this.roles,
    required this.users,
  });

  final List<PermissionItem> permissions;
  final List<RbacRole> roles;
  final List<ManagedUser> users;

  @override
  List<Object?> get props => [permissions, roles, users];
}
