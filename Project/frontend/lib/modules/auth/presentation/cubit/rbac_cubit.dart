import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/dio_error_parser.dart';
import '../../domain/entities/rbac_entities.dart';
import '../../domain/usecases/assign_user_role_usecase.dart';
import '../../domain/usecases/create_custom_role_usecase.dart';
import '../../domain/usecases/create_staff_usecase.dart';
import '../../domain/usecases/delete_custom_role_usecase.dart';
import '../../domain/usecases/get_rbac_overview_usecase.dart';
import '../../domain/usecases/update_role_permissions_usecase.dart';

class RbacState extends Equatable {
  const RbacState({
    this.permissions = const [],
    this.roles = const [],
    this.users = const [],
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
  });

  final List<PermissionItem> permissions;
  final List<RbacRole> roles;
  final List<ManagedUser> users;
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;

  RbacState copyWith({
    List<PermissionItem>? permissions,
    List<RbacRole>? roles,
    List<ManagedUser>? users,
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
  }) {
    return RbacState(
      permissions: permissions ?? this.permissions,
      roles: roles ?? this.roles,
      users: users ?? this.users,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
    permissions,
    roles,
    users,
    isLoading,
    errorMessage,
    successMessage,
  ];
}

class RbacCubit extends Cubit<RbacState> {
  RbacCubit({
    required GetRbacOverviewUseCase getOverview,
    required CreateCustomRoleUseCase createRole,
    required DeleteCustomRoleUseCase deleteRole,
    required AssignUserRoleUseCase assignRole,
    required CreateStaffUseCase createStaff,
    UpdateRolePermissionsUseCase? updateRolePermissions,
  }) : _getOverview = getOverview,
       _createRole = createRole,
       _deleteRole = deleteRole,
       _assignRole = assignRole,
       _createStaff = createStaff,
       _updateRolePermissions = updateRolePermissions,
       super(const RbacState());

  final GetRbacOverviewUseCase _getOverview;
  final CreateCustomRoleUseCase _createRole;
  final DeleteCustomRoleUseCase _deleteRole;
  final AssignUserRoleUseCase _assignRole;
  final CreateStaffUseCase _createStaff;
  final UpdateRolePermissionsUseCase? _updateRolePermissions;

  Future<void> load({bool includeUsers = true}) async {
    emit(
      state.copyWith(isLoading: true, errorMessage: null, successMessage: null),
    );
    try {
      final data = await _getOverview(includeUsers: includeUsers);
      emit(
        RbacState(
          permissions: data.permissions,
          roles: data.roles,
          users: data.users,
        ),
      );
    } catch (err) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
    }
  }

  Future<bool> createCustomRole({
    required String name,
    required String displayName,
    String? description,
    required List<String> permissionIds,
  }) async {
    try {
      await _createRole(
        name: name,
        displayName: displayName,
        description: description,
        permissionIds: permissionIds,
      );
      await load();
      emit(state.copyWith(successMessage: 'Role kustom berhasil dibuat'));
      return true;
    } catch (err) {
      emit(state.copyWith(errorMessage: extractServerErrorMessage(err)));
      return false;
    }
  }

  Future<void> deleteCustomRole(String roleId) async {
    try {
      await _deleteRole(roleId);
      await load();
      emit(state.copyWith(successMessage: 'Role kustom dihapus'));
    } catch (err) {
      emit(state.copyWith(errorMessage: extractServerErrorMessage(err)));
    }
  }

  Future<bool> assignRoleToUser({
    required String userId,
    required String roleId,
    String? buildingId,
  }) async {
    try {
      await _assignRole(userId: userId, roleId: roleId, buildingId: buildingId);
      await load();
      emit(state.copyWith(successMessage: 'Role berhasil ditugaskan'));
      return true;
    } catch (err) {
      emit(state.copyWith(errorMessage: extractServerErrorMessage(err)));
      return false;
    }
  }

  Future<bool> registerStaff({
    required String name,
    required String email,
    required String password,
    String? phone,
    required String roleId,
    String? buildingId,
  }) async {
    try {
      await _createStaff(
        name: name,
        email: email,
        password: password,
        phone: phone,
        roleId: roleId,
        buildingId: buildingId,
      );
      await load();
      emit(state.copyWith(successMessage: 'Akun staf berhasil dibuat'));
      return true;
    } catch (err) {
      emit(state.copyWith(errorMessage: extractServerErrorMessage(err)));
      return false;
    }
  }

  Future<bool> saveRolePermissions({
    required String roleId,
    required List<String> permissionIds,
  }) async {
    final useCase = _updateRolePermissions;
    if (useCase == null) return false;
    try {
      await useCase(roleId: roleId, permissionIds: permissionIds);
      await load();
      emit(state.copyWith(successMessage: 'Izin role berhasil diperbarui'));
      return true;
    } catch (err) {
      emit(state.copyWith(errorMessage: extractServerErrorMessage(err)));
      return false;
    }
  }
}
