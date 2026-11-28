import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/app_empty_state.dart';
import '../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../../domain/entities/building.dart';
import '../cubit/building_context_cubit.dart';
import '../cubit/building_settings_cubit.dart';

@RoutePage()
class BuildingsPage extends StatefulWidget {
  const BuildingsPage({super.key});

  @override
  State<BuildingsPage> createState() => _BuildingsPageState();
}

class _BuildingsPageState extends State<BuildingsPage> {
  late final BuildingSettingsCubit _settingsCubit;

  @override
  void initState() {
    super.initState();
    _settingsCubit = sl<BuildingSettingsCubit>();
    final active = context.read<BuildingContextCubit>().state.activeBuilding;
    if (active != null) {
      _settingsCubit.load(active.id);
    }
  }

  @override
  void dispose() {
    _settingsCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;
    final bState = context.watch<BuildingContextCubit>().state;

    return BlocProvider.value(
      value: _settingsCubit,
      child: BlocListener<BuildingContextCubit, BuildingContextState>(
        listenWhen: (p, c) => p.activeBuilding?.id != c.activeBuilding?.id,
        listener: (context, state) {
          if (state.activeBuilding != null) {
            _settingsCubit.load(state.activeBuilding!.id);
          }
        },
        child: AppShellScaffold(
          title: 'Gedung & Kebijakan Operasional',
          activeRouteName: BuildingsRoute.name,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeaderBar(
                canCreate:
                    user?.isOwner == true ||
                    (user?.hasPermission('building:write') ?? false),
                onAddPressed: () => _showAddBuildingDialog(context),
              ),
              const SizedBox(height: AppSpacing.md),
              if (bState.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Text(
                    bState.errorMessage!,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
              if (bState.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (bState.buildings.isEmpty)
                const AppEmptyState(
                  message:
                      'Belum ada gedung terdaftar. Tambahkan gedung pertama.',
                )
              else ...[
                _BuildingListWrap(
                  buildings: bState.buildings,
                  activeId: bState.activeBuilding?.id,
                ),
                const SizedBox(height: AppSpacing.lg),
                if (bState.activeBuilding != null)
                  _SettingsSection(building: bState.activeBuilding!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddBuildingDialog(BuildContext context) async {
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final cubit = context.read<BuildingContextCubit>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Gedung Baru'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Kode Gedung (mis. GDG-A)',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Gedung'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: addressCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Alamat Lengkap'),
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
            label: 'Simpan',
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await cubit.createNewBuilding(
        code: codeCtrl.text.trim(),
        name: nameCtrl.text.trim(),
        address: addressCtrl.text.trim(),
      );
    }
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({required this.canCreate, required this.onAddPressed});

  final bool canCreate;
  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('Daftar Gedung', style: Theme.of(context).textTheme.titleMedium),
        const Spacer(),
        if (canCreate)
          AppButton(
            label: 'Tambah Gedung',
            icon: Icons.add,
            onPressed: onAddPressed,
          ),
      ],
    );
  }
}

class _BuildingListWrap extends StatelessWidget {
  const _BuildingListWrap({required this.buildings, this.activeId});

  final List<BuildingEntity> buildings;
  final String? activeId;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        for (final b in buildings)
          SizedBox(
            width: 300,
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                side: BorderSide(
                  color: b.id == activeId
                      ? AppColors.primary
                      : AppColors.border,
                  width: b.id == activeId ? 2 : 1,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                onTap: () =>
                    context.read<BuildingContextCubit>().selectBuilding(b),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${b.code} · ${b.name}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        b.address,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text('Total kamar: ${b.totalRooms}'),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SettingsSection extends StatefulWidget {
  const _SettingsSection({required this.building});

  final BuildingEntity building;

  @override
  State<_SettingsSection> createState() => _SettingsSectionState();
}

class _SettingsSectionState extends State<_SettingsSection> {
  BuildingSettingsEntity? _draft;
  final _minMonthsCtrl = TextEditingController();
  final _dpAmountCtrl = TextEditingController();
  final _graceDaysCtrl = TextEditingController();
  final _feeValueCtrl = TextEditingController();

  @override
  void dispose() {
    _minMonthsCtrl.dispose();
    _dpAmountCtrl.dispose();
    _graceDaysCtrl.dispose();
    _feeValueCtrl.dispose();
    super.dispose();
  }

  void _syncControllers(BuildingSettingsEntity s) {
    _draft = s;
    _minMonthsCtrl.text = s.minRentalMonths.toString();
    _dpAmountCtrl.text = s.dpAmount;
    _graceDaysCtrl.text = s.cancellationGraceDays.toString();
    _feeValueCtrl.text = s.cancellationFeeValue;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BuildingSettingsCubit, BuildingSettingsState>(
      listener: (context, state) {
        if (state.settings != null) _syncControllers(state.settings!);
      },
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        final draft = _draft ?? state.settings;
        if (draft == null) {
          return AppEmptyState(
            message: state.errorMessage ?? 'Pengaturan gedung belum tersedia',
          );
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kebijakan & Saklar Modul — ${widget.building.name}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                _PolicyDropdownRow(
                  draft: draft,
                  onChanged: (next) => setState(() => _draft = next),
                ),
                const SizedBox(height: AppSpacing.md),
                _PolicyNumberRow(
                  minMonthsCtrl: _minMonthsCtrl,
                  dpAmountCtrl: _dpAmountCtrl,
                  graceDaysCtrl: _graceDaysCtrl,
                  feeValueCtrl: _feeValueCtrl,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Saklar Modul Opsional (Plug & Play — Uji Skenario A–E)',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                _ModuleToggleGrid(
                  draft: draft,
                  onChanged: (next) => setState(() => _draft = next),
                ),
                const SizedBox(height: AppSpacing.md),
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
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: 'Simpan Pengaturan',
                  icon: Icons.save_outlined,
                  isLoading: state.isSaving,
                  onPressed: () {
                    final updated = draft.copyWith(
                      minRentalMonths:
                          int.tryParse(_minMonthsCtrl.text) ??
                          draft.minRentalMonths,
                      dpAmount: _dpAmountCtrl.text.trim(),
                      cancellationGraceDays:
                          int.tryParse(_graceDaysCtrl.text) ??
                          draft.cancellationGraceDays,
                      cancellationFeeValue: _feeValueCtrl.text.trim(),
                    );
                    context.read<BuildingSettingsCubit>().save(
                      widget.building.id,
                      updated,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PolicyDropdownRow extends StatelessWidget {
  const _PolicyDropdownRow({required this.draft, required this.onChanged});

  final BuildingSettingsEntity draft;
  final ValueChanged<BuildingSettingsEntity> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        _LabeledDropdown(
          label: 'Kebijakan Booking',
          value: draft.bookingPolicy,
          items: const [
            'ADMIN_ASSIGN_ONLY',
            'SELF_SERVICE_APPROVAL',
            'SELF_SERVICE_INSTANT',
          ],
          onChanged: (v) => onChanged(draft.copyWith(bookingPolicy: v)),
        ),
        _LabeledDropdown(
          label: 'Mode DP / Bayar Awal',
          value: draft.bookingFeeMode,
          items: const ['FULL_MONTH', 'FIXED_DP', 'NO_DP'],
          onChanged: (v) => onChanged(draft.copyWith(bookingFeeMode: v)),
        ),
        _LabeledDropdown(
          label: 'Potongan Pembatalan',
          value: draft.cancellationFeeType,
          items: const ['NONE', 'PERCENTAGE', 'FIXED'],
          onChanged: (v) => onChanged(draft.copyWith(cancellationFeeType: v)),
        ),
        _LabeledDropdown(
          label: 'Kebijakan Batal Terlambat',
          value: draft.lateCancellationPolicy,
          items: const ['FORFEIT', 'MANUAL_OVERRIDE'],
          onChanged: (v) =>
              onChanged(draft.copyWith(lateCancellationPolicy: v)),
        ),
      ],
    );
  }
}

class _LabeledDropdown extends StatelessWidget {
  const _LabeledDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final i in items)
            DropdownMenuItem(
              value: i,
              child: Text(i, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}

class _PolicyNumberRow extends StatelessWidget {
  const _PolicyNumberRow({
    required this.minMonthsCtrl,
    required this.dpAmountCtrl,
    required this.graceDaysCtrl,
    required this.feeValueCtrl,
  });

  final TextEditingController minMonthsCtrl;
  final TextEditingController dpAmountCtrl;
  final TextEditingController graceDaysCtrl;
  final TextEditingController feeValueCtrl;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        SizedBox(
          width: 180,
          child: TextField(
            controller: minMonthsCtrl,
            decoration: const InputDecoration(labelText: 'Min Sewa (Bulan)'),
          ),
        ),
        SizedBox(
          width: 180,
          child: TextField(
            controller: dpAmountCtrl,
            decoration: const InputDecoration(labelText: 'Nominal DP (Rp)'),
          ),
        ),
        SizedBox(
          width: 180,
          child: TextField(
            controller: graceDaysCtrl,
            decoration: const InputDecoration(labelText: 'Batas Refund (Hari)'),
          ),
        ),
        SizedBox(
          width: 180,
          child: TextField(
            controller: feeValueCtrl,
            decoration: const InputDecoration(labelText: 'Nilai Potongan'),
          ),
        ),
      ],
    );
  }
}

class _ModuleToggleGrid extends StatelessWidget {
  const _ModuleToggleGrid({required this.draft, required this.onChanged});

  final BuildingSettingsEntity draft;
  final ValueChanged<BuildingSettingsEntity> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        _ToggleChip(
          label: 'O1 Finance & Billing',
          value: draft.isFinanceActive,
          onChanged: (v) => onChanged(draft.copyWith(isFinanceActive: v)),
        ),
        _ToggleChip(
          label: 'O2 Maintenance',
          value: draft.isMaintenanceActive,
          onChanged: (v) => onChanged(draft.copyWith(isMaintenanceActive: v)),
        ),
        _ToggleChip(
          label: 'O3 Asset & Inventory',
          value: draft.isInventoryActive,
          onChanged: (v) => onChanged(draft.copyWith(isInventoryActive: v)),
        ),
        _ToggleChip(
          label: 'O4 Guest Logging',
          value: draft.isGuestActive,
          onChanged: (v) => onChanged(draft.copyWith(isGuestActive: v)),
        ),
        _ToggleChip(
          label: 'O5 Notification',
          value: draft.isNotificationActive,
          onChanged: (v) => onChanged(draft.copyWith(isNotificationActive: v)),
        ),
        _ToggleChip(
          label: 'O6 AI / MCP Assistant',
          value: draft.isAiActive,
          onChanged: (v) => onChanged(draft.copyWith(isAiActive: v)),
        ),
      ],
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label, style: const TextStyle(fontSize: 13)),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
