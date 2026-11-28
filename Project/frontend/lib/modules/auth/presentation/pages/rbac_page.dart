import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/kost_palette.dart';
import '../../../building/domain/entities/building.dart';
import '../../../building/presentation/cubit/building_context_cubit.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../../../shared/presentation/widgets/kost_board_card.dart';
import '../../domain/entities/rbac_entities.dart';
import '../bloc/auth_bloc.dart';
import '../cubit/rbac_cubit.dart';

@RoutePage()
class RbacPage extends StatefulWidget {
  const RbacPage({super.key});

  @override
  State<RbacPage> createState() => _RbacPageState();
}

class _RbacPageState extends State<RbacPage> {
  late final RbacCubit _cubit;
  String? _selectedRoleId;

  @override
  void initState() {
    super.initState();
    _cubit = sl<RbacCubit>();
    final user = context.read<AuthBloc>().state.user;
    final includeUsers =
        (user?.isOwner ?? false) ||
        (user?.hasPermission('staff:manage') ?? false);
    _cubit.load(includeUsers: includeUsers);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final buildings = context.watch<BuildingContextCubit>().state.buildings;
    final isWide = MediaQuery.sizeOf(context).width >= 960;

    return BlocProvider.value(
      value: _cubit,
      child: AppShellScaffold(
        title: 'Dynamic RBAC & Manajemen Staf',
        activeRouteName: RbacRoute.name,
        body: BlocConsumer<RbacCubit, RbacState>(
          listener: (context, state) {
            if (state.successMessage != null) {
              KostToast.show(
                context,
                title: 'RBAC Diperbarui',
                subtitle: state.successMessage,
                tone: KostToastTone.green,
              );
            }
          },
          builder: (context, state) {
            if (state.isLoading) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final activeRole = state.roles.isEmpty
                ? null
                : state.roles.firstWhere(
                    (r) => r.id == _selectedRoleId,
                    orElse: () => state.roles.first,
                  );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      state.errorMessage!,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: p.pillRoseFg,
                      ),
                    ),
                  ),
                if (state.successMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      state.successMessage!,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: p.pillGreenFg,
                      ),
                    ),
                  ),

                // 2-Column Dynamic Role Builder
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: _RoleListCard(
                          roles: state.roles,
                          selectedRoleId: activeRole?.id,
                          onSelect: (id) =>
                              setState(() => _selectedRoleId = id),
                          onCreateRole: () =>
                              _showCreateRoleDialog(context, state.permissions),
                          onDeleteRole: _cubit.deleteCustomRole,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 7,
                        child: _RolePermissionsPanel(
                          role: activeRole,
                          allPermissions: state.permissions,
                          onSavePermissions: (roleId, ids) =>
                              _cubit.saveRolePermissions(
                                roleId: roleId,
                                permissionIds: ids,
                              ),
                        ),
                      ),
                    ],
                  )
                else ...[
                  _RoleListCard(
                    roles: state.roles,
                    selectedRoleId: activeRole?.id,
                    onSelect: (id) => setState(() => _selectedRoleId = id),
                    onCreateRole: () =>
                        _showCreateRoleDialog(context, state.permissions),
                    onDeleteRole: _cubit.deleteCustomRole,
                  ),
                  const SizedBox(height: 16),
                  _RolePermissionsPanel(
                    role: activeRole,
                    allPermissions: state.permissions,
                    onSavePermissions: (roleId, ids) =>
                        _cubit.saveRolePermissions(
                          roleId: roleId,
                          permissionIds: ids,
                        ),
                  ),
                ],

                const SizedBox(height: 24),
                KostBoardCard(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pengguna & Staf',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: p.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Kelola akun pengelola dan penugasan role per gedung.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AppButton(
                            label: 'Tambah Akun Staf',
                            icon: Icons.person_add_outlined,
                            variant: AppButtonVariant.secondary,
                            onPressed: state.roles.isEmpty
                                ? null
                                : () => _showCreateStaffDialog(
                                    context,
                                    state.roles,
                                    buildings,
                                  ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      for (final u in state.users)
                        _buildUserRow(context, u, state.roles, buildings),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildUserRow(
    BuildContext context,
    ManagedUser u,
    List<RbacRole> roles,
    List<BuildingEntity> buildings,
  ) {
    final p = context.kost;
    final uniqueRoleNames = <String>{
      for (final r in u.roles) r.displayName,
    }.toList();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surfaceSubtle,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 10,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: p.navActiveBg,
                child: Text(
                  u.name.isNotEmpty ? u.name[0].toUpperCase() : 'U',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: p.navActiveFg,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${u.name} (${u.email})',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (uniqueRoleNames.isEmpty)
                    Text(
                      'Belum memiliki role',
                      style: TextStyle(fontSize: 11.5, color: p.textMuted),
                    )
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final roleName in uniqueRoleNames)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: p.pillAmberBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              roleName,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: p.pillAmberFg,
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ],
          ),
          AppButton(
            label: 'Tugaskan Role',
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                _showAssignRoleDialog(context, u, roles, buildings),
          ),
        ],
      ),
    );
  }

  Future<void> _showCreateRoleDialog(
    BuildContext context,
    List<PermissionItem> permissions,
  ) async {
    final nameCtrl = TextEditingController();
    final displayCtrl = TextEditingController();
    final selectedIds = <String>{};

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Buat Role Kustom Baru'),
          content: SizedBox(
            width: 460,
            height: 420,
            child: Column(
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Slug (mis. security_guard)',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: displayCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Tampilan'),
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: ListView(
                    children: [
                      for (final perm in permissions)
                        CheckboxListTile(
                          dense: true,
                          title: Text('${perm.name} (${perm.module})'),
                          value: selectedIds.contains(perm.id),
                          onChanged: (v) {
                            setModalState(() {
                              if (v == true) {
                                selectedIds.add(perm.id);
                              } else {
                                selectedIds.remove(perm.id);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            AppButton(
              label: 'Batal',
              variant: AppButtonVariant.ghost,
              onPressed: () => Navigator.of(ctx).pop(false),
            ),
            AppButton(
              label: 'Simpan Role',
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      await _cubit.createCustomRole(
        name: nameCtrl.text.trim(),
        displayName: displayCtrl.text.trim(),
        permissionIds: selectedIds.toList(),
      );
    }
  }

  Future<void> _showAssignRoleDialog(
    BuildContext context,
    ManagedUser user,
    List<RbacRole> roles,
    List<BuildingEntity> buildings,
  ) async {
    if (roles.isEmpty) return;
    String roleId = roles.first.id;
    String? buildingId = buildings.isNotEmpty ? buildings.first.id : null;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Tugaskan Role ke ${user.name}'),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: roleId,
                decoration: const InputDecoration(labelText: 'Role'),
                items: [
                  for (final r in roles)
                    DropdownMenuItem(value: r.id, child: Text(r.displayName)),
                ],
                onChanged: (v) {
                  if (v != null) roleId = v;
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: buildingId,
                decoration: const InputDecoration(labelText: 'Gedung'),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Global (Owner)'),
                  ),
                  for (final b in buildings)
                    DropdownMenuItem(value: b.id, child: Text(b.name)),
                ],
                onChanged: (v) => buildingId = v,
              ),
            ],
          ),
        ),
        actions: [
          AppButton(
            label: 'Batal',
            variant: AppButtonVariant.ghost,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          AppButton(
            label: 'Tugaskan',
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (ok == true) {
      await _cubit.assignRoleToUser(
        userId: user.id,
        roleId: roleId,
        buildingId: buildingId,
      );
    }
  }

  Future<void> _showCreateStaffDialog(
    BuildContext context,
    List<RbacRole> roles,
    List<BuildingEntity> buildings,
  ) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    String roleId = roles.first.id;
    String? buildingId = buildings.isNotEmpty ? buildings.first.id : null;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buat Akun Staf Baru'),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password Awal (min 8)',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: roleId,
                decoration: const InputDecoration(labelText: 'Role'),
                items: [
                  for (final r in roles)
                    DropdownMenuItem(value: r.id, child: Text(r.displayName)),
                ],
                onChanged: (v) {
                  if (v != null) roleId = v;
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: buildingId,
                decoration: const InputDecoration(
                  labelText: 'Gedung Penugasan',
                ),
                items: [
                  for (final b in buildings)
                    DropdownMenuItem(value: b.id, child: Text(b.name)),
                ],
                onChanged: (v) => buildingId = v,
              ),
            ],
          ),
        ),
        actions: [
          AppButton(
            label: 'Batal',
            variant: AppButtonVariant.ghost,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          AppButton(
            label: 'Buat Akun',
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (ok == true) {
      await _cubit.registerStaff(
        name: nameCtrl.text.trim(),
        email: emailCtrl.text.trim(),
        password: passCtrl.text,
        roleId: roleId,
        buildingId: buildingId,
      );
    }
  }
}

class _RoleListCard extends StatelessWidget {
  const _RoleListCard({
    required this.roles,
    required this.selectedRoleId,
    required this.onSelect,
    required this.onCreateRole,
    required this.onDeleteRole,
  });

  final List<RbacRole> roles;
  final String? selectedRoleId;
  final ValueChanged<String> onSelect;
  final VoidCallback onCreateRole;
  final ValueChanged<String> onDeleteRole;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return KostBoardCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Daftar Role',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
              ),
              AppButton(
                label: 'Buat Role Kustom',
                icon: Icons.add_rounded,
                variant: AppButtonVariant.amber,
                onPressed: onCreateRole,
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final role in roles)
            _SelectableRoleItem(
              role: role,
              selected: role.id == selectedRoleId,
              onTap: () => onSelect(role.id),
              onDelete: role.isSystem ? null : () => onDeleteRole(role.id),
            ),
        ],
      ),
    );
  }
}

class _SelectableRoleItem extends StatelessWidget {
  const _SelectableRoleItem({
    required this.role,
    required this.selected,
    required this.onTap,
    this.onDelete,
  });

  final RbacRole role;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final permLabel = role.name == 'owner'
        ? 'Akses Penuh Pemilik (*) · Sistem'
        : '${role.permissions.length} izin${role.isSystem ? " · Sistem" : ""}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? p.navActiveBg : p.surfaceSubtle,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? p.navActiveBg : p.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${role.displayName} (${role.name})',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: selected ? p.navActiveFg : p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      permLabel,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: selected
                            ? p.navActiveFg.withValues(alpha: 0.78)
                            : p.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (onDelete != null)
                IconButton(
                  tooltip: 'Hapus Role Kustom',
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: selected ? p.navActiveFg : p.pillRoseFg,
                  ),
                  onPressed: onDelete,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RolePermissionsPanel extends StatefulWidget {
  const _RolePermissionsPanel({
    required this.role,
    required this.allPermissions,
    required this.onSavePermissions,
  });

  final RbacRole? role;
  final List<PermissionItem> allPermissions;
  final Future<bool> Function(String roleId, List<String> permissionIds)
  onSavePermissions;

  @override
  State<_RolePermissionsPanel> createState() => _RolePermissionsPanelState();
}

class _RolePermissionsPanelState extends State<_RolePermissionsPanel> {
  late Set<String> _selectedIds;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _syncSelected();
  }

  @override
  void didUpdateWidget(covariant _RolePermissionsPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.role?.id != widget.role?.id ||
        oldWidget.role?.permissions.length != widget.role?.permissions.length) {
      _syncSelected();
    }
  }

  void _syncSelected() {
    final role = widget.role;
    if (role == null) {
      _selectedIds = {};
      return;
    }
    _selectedIds = {
      for (final p in widget.allPermissions)
        if (role.permissions.any((rp) => rp.id == p.id || rp.name == p.name))
          p.id,
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final role = widget.role;
    if (role == null) {
      return const SizedBox.shrink();
    }
    final isOwnerRole = role.name == 'owner';
    final isEditable = !role.isSystem;

    return KostBoardCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Izin Granular — ${role.displayName}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    isOwnerRole
                        ? 'Role Pemilik Kost memiliki akses penuh otomatis ke seluruh modul & gedung.'
                        : (isEditable
                              ? 'Centang izin modul yang diinginkan lalu klik Simpan Izin.'
                              : 'Daftar izin modul bawaan sistem untuk peran ini.'),
                    style: TextStyle(fontSize: 12, color: p.textSecondary),
                  ),
                ],
              ),
              if (isOwnerRole)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: p.pillAmberBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Akses Penuh (*)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: p.pillAmberFg,
                    ),
                  ),
                )
              else if (isEditable)
                AppButton(
                  label: 'Simpan Izin',
                  icon: Icons.save_outlined,
                  isLoading: _isSaving,
                  onPressed: _isSaving
                      ? null
                      : () async {
                          setState(() => _isSaving = true);
                          await widget.onSavePermissions(
                            role.id,
                            _selectedIds.toList(),
                          );
                          if (mounted) setState(() => _isSaving = false);
                        },
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (widget.allPermissions.isEmpty)
            Text(
              'Daftar izin belum dimuat.',
              style: TextStyle(fontSize: 12, color: p.textMuted),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final perm in widget.allPermissions)
                  Builder(
                    builder: (context) {
                      final active =
                          isOwnerRole ||
                          (isEditable
                              ? _selectedIds.contains(perm.id)
                              : role.permissions.any(
                                  (rp) =>
                                      rp.id == perm.id || rp.name == perm.name,
                                ));
                      final chip = Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: active ? p.pillGreenBg : p.surfaceSubtle,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: active
                                ? p.pillGreenFg.withValues(alpha: 0.3)
                                : p.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              active
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 14,
                              color: active ? p.pillGreenFg : p.textMuted,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              perm.name,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: active ? p.pillGreenFg : p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );

                      if (!isEditable) return chip;
                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          setState(() {
                            if (active) {
                              _selectedIds.remove(perm.id);
                            } else {
                              _selectedIds.add(perm.id);
                            }
                          });
                        },
                        child: chip,
                      );
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
