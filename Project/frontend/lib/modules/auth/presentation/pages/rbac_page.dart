import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../building/domain/entities/building.dart';
import '../../../building/presentation/cubit/building_context_cubit.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/app_shell_scaffold.dart';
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
    final buildings = context.watch<BuildingContextCubit>().state.buildings;

    return BlocProvider.value(
      value: _cubit,
      child: AppShellScaffold(
        title: 'Dynamic RBAC & Manajemen Staf',
        activeRouteName: RbacRoute.name,
        body: BlocBuilder<RbacCubit, RbacState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.errorMessage != null)
                  Text(
                    state.errorMessage!,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                if (state.successMessage != null)
                  Text(
                    state.successMessage!,
                    style: const TextStyle(color: AppColors.success),
                  ),
                Row(
                  children: [
                    Text(
                      'Daftar Role',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    AppButton(
                      label: 'Buat Role Kustom',
                      icon: Icons.add,
                      onPressed: () =>
                          _showCreateRoleDialog(context, state.permissions),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final role in state.roles)
                  Card(
                    child: ListTile(
                      title: Text('${role.displayName} (${role.name})'),
                      subtitle: Text(
                        '${role.permissions.length} izin${role.isSystem ? " · Sistem" : ""}',
                      ),
                      trailing: role.isSystem
                          ? null
                          : IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.danger,
                              ),
                              onPressed: () => _cubit.deleteCustomRole(role.id),
                            ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Text(
                      'Pengguna & Staf',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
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
                const SizedBox(height: AppSpacing.sm),
                for (final u in state.users)
                  Card(
                    child: ListTile(
                      title: Text('${u.name} (${u.email})'),
                      subtitle: Text(
                        u.roles.isEmpty
                            ? 'Belum memiliki role'
                            : u.roles.map((r) => r.displayName).join(', '),
                      ),
                      trailing: AppButton(
                        label: 'Tugaskan Role',
                        variant: AppButtonVariant.secondary,
                        onPressed: () => _showAssignRoleDialog(
                          context,
                          u,
                          state.roles,
                          buildings,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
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
                      for (final p in permissions)
                        CheckboxListTile(
                          dense: true,
                          title: Text('${p.name} (${p.module})'),
                          value: selectedIds.contains(p.id),
                          onChanged: (v) {
                            setModalState(() {
                              if (v == true) {
                                selectedIds.add(p.id);
                              } else {
                                selectedIds.remove(p.id);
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
