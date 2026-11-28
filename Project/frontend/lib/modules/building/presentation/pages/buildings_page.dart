import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/kost_palette.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/app_empty_state.dart';
import '../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../../../shared/presentation/widgets/kost_board_card.dart';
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
    final p = context.kost;
    final user = context.watch<AuthBloc>().state.user;
    final bState = context.watch<BuildingContextCubit>().state;
    final canCreate =
        user?.isOwner == true ||
        (user?.hasPermission('building:write') ?? false);

    return BlocProvider.value(
      value: _settingsCubit,
      child: BlocListener<BuildingContextCubit, BuildingContextState>(
        listenWhen: (p, c) => p.activeBuilding?.id != c.activeBuilding?.id,
        listener: (_, state) {
          if (state.activeBuilding != null) {
            _settingsCubit.load(state.activeBuilding!.id);
          }
        },
        child: AppShellScaffold(
          title: 'Gedung & Kebijakan Operasional',
          activeRouteName: BuildingsRoute.name,
          headerFilters: bState.buildings.isNotEmpty
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final b in bState.buildings) ...[
                        KostFilterPill(
                          label: '${b.code} — ${b.name}',
                          count: b.totalRooms,
                          selected: b.id == bState.activeBuilding?.id,
                          onTap: () => context
                              .read<BuildingContextCubit>()
                              .selectBuilding(b),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                )
              : null,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeaderBar(
                canCreate: canCreate,
                onAddPressed: () => _showAddBuildingDialog(context),
              ),
              const SizedBox(height: 14),
              if (bState.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.pillRoseBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      bState.errorMessage!,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: p.pillRoseFg,
                      ),
                    ),
                  ),
                ),
              if (bState.isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (bState.buildings.isEmpty)
                const AppEmptyState(
                  message:
                      'Belum ada gedung terdaftar. Tambahkan gedung pertama.',
                )
              else ...[
                _BuildingListWrap(
                  buildings: bState.buildings,
                  activeId: bState.activeBuilding?.id,
                  canEdit: canCreate,
                  onEdit: (b) => _showEditBuildingDialog(context, b),
                ),
                const SizedBox(height: 22),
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
          width: 420,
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
      if (context.mounted) {
        KostToast.show(
          context,
          title: 'Gedung Ditambahkan',
          subtitle: '${codeCtrl.text.trim()} — ${nameCtrl.text.trim()}',
          tone: KostToastTone.green,
        );
      }
    }
  }

  Future<void> _showEditBuildingDialog(
    BuildContext context,
    BuildingEntity building,
  ) async {
    final codeCtrl = TextEditingController(text: building.code);
    final nameCtrl = TextEditingController(text: building.name);
    final addressCtrl = TextEditingController(text: building.address);
    final cubit = context.read<BuildingContextCubit>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit Gedung ${building.code}'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeCtrl,
                decoration: const InputDecoration(labelText: 'Kode Gedung'),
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
      final ok = await cubit.updateExistingBuilding(
        id: building.id,
        code: codeCtrl.text.trim(),
        name: nameCtrl.text.trim(),
        address: addressCtrl.text.trim(),
      );
      if (ok && context.mounted) {
        KostToast.show(
          context,
          title: 'Gedung Diperbarui',
          subtitle: '${codeCtrl.text.trim()} — ${nameCtrl.text.trim()}',
          tone: KostToastTone.green,
        );
      }
    }
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({required this.canCreate, required this.onAddPressed});

  final bool canCreate;
  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Row(
      children: [
        Text(
          'Daftar Gedung Multi-Tenant',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: p.textPrimary,
          ),
        ),
        const Spacer(),
        if (canCreate)
          AppButton(
            label: 'Tambah Gedung',
            icon: Icons.add_rounded,
            onPressed: onAddPressed,
          ),
      ],
    );
  }
}

class _BuildingListWrap extends StatelessWidget {
  const _BuildingListWrap({
    required this.buildings,
    this.activeId,
    this.canEdit = false,
    this.onEdit,
  });

  final List<BuildingEntity> buildings;
  final String? activeId;
  final bool canEdit;
  final ValueChanged<BuildingEntity>? onEdit;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        for (final b in buildings)
          SizedBox(
            width: 320,
            child: KostBoardCard(
              borderColor: b.id == activeId ? p.amber : null,
              borderWidth: b.id == activeId ? 2 : 1,
              onTap: () =>
                  context.read<BuildingContextCubit>().selectBuilding(b),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: b.id == activeId ? p.amber : p.iconWell,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          Icons.apartment_rounded,
                          size: 18,
                          color: b.id == activeId
                              ? const Color(0xFF111113)
                              : p.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${b.code} · ${b.name}',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                      if (canEdit && onEdit != null)
                        IconButton(
                          tooltip: 'Edit Gedung',
                          icon: Icon(
                            Icons.edit_outlined,
                            size: 17,
                            color: p.textSecondary,
                          ),
                          onPressed: () => onEdit!(b),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    b.address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: p.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  Divider(color: p.border),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total kamar: ${b.totalRooms}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: p.textPrimary,
                        ),
                      ),
                      if (b.id == activeId)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: p.pillAmberBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Aktif',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: p.pillAmberFg,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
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

  int _activeModuleCount(BuildingSettingsEntity s) {
    return [
      s.isFinanceActive,
      s.isMaintenanceActive,
      s.isInventoryActive,
      s.isGuestActive,
      s.isNotificationActive,
      s.isAiActive,
    ].where((e) => e).length;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return BlocConsumer<BuildingSettingsCubit, BuildingSettingsState>(
      listener: (context, state) {
        if (state.settings != null) _syncControllers(state.settings!);
        if (state.successMessage != null) {
          KostToast.show(
            context,
            title: 'Pengaturan Disimpan',
            subtitle: '${widget.building.name} telah diperbarui.',
            tone: KostToastTone.green,
          );
        }
      },
      builder: (context, state) {
        if (state.isLoading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final draft = _draft ?? state.settings;
        if (draft == null) {
          return AppEmptyState(
            message: state.errorMessage ?? 'Pengaturan gedung belum tersedia',
          );
        }

        return KostBoardCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kebijakan & Saklar Modul — ${widget.building.name}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Sesuaikan kebijakan pemesanan, DP, pembatalan, dan aktifkan modul opsional per gedung.',
                        style: TextStyle(fontSize: 12, color: p.textSecondary),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: p.pillAmberBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${_activeModuleCount(draft)}/6 Modul Aktif',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: p.pillAmberFg,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _PolicyDropdownRow(
                draft: draft,
                onChanged: (next) => setState(() => _draft = next),
              ),
              const SizedBox(height: 16),
              _PolicyNumberRow(
                minMonthsCtrl: _minMonthsCtrl,
                dpAmountCtrl: _dpAmountCtrl,
                graceDaysCtrl: _graceDaysCtrl,
                feeValueCtrl: _feeValueCtrl,
              ),
              const SizedBox(height: 22),
              Divider(color: p.border),
              const SizedBox(height: 18),
              Text(
                'Saklar Modul Opsional (Plug & Play — Uji Skenario A–E)',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              _ModuleToggleGrid(
                draft: draft,
                onChanged: (next) => setState(() => _draft = next),
              ),
              const SizedBox(height: 16),
              if (state.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    state.errorMessage!,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: p.pillRoseFg,
                    ),
                  ),
                ),
              if (state.successMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    state.successMessage!,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: p.pillGreenFg,
                    ),
                  ),
                ),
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
      spacing: 14,
      runSpacing: 14,
      children: [
        _LabeledDropdown(
          width: 280,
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
          width: 240,
          label: 'Mode DP / Bayar Awal',
          value: draft.bookingFeeMode,
          items: const ['FULL_MONTH', 'FIXED_DP', 'NO_DP'],
          onChanged: (v) => onChanged(draft.copyWith(bookingFeeMode: v)),
        ),
        _LabeledDropdown(
          width: 220,
          label: 'Potongan Pembatalan',
          value: draft.cancellationFeeType,
          items: const ['NONE', 'PERCENTAGE', 'FIXED'],
          onChanged: (v) => onChanged(draft.copyWith(cancellationFeeType: v)),
        ),
        _LabeledDropdown(
          width: 240,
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
    required this.width,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final double width;
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return SizedBox(
      width: width,
      child: DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: value,
        dropdownColor: p.surface,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: p.textPrimary,
        ),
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
      spacing: 14,
      runSpacing: 14,
      children: [
        SizedBox(
          width: 200,
          child: TextField(
            controller: minMonthsCtrl,
            decoration: const InputDecoration(labelText: 'Min Sewa (Bulan)'),
          ),
        ),
        SizedBox(
          width: 200,
          child: TextField(
            controller: dpAmountCtrl,
            decoration: const InputDecoration(labelText: 'Nominal DP (Rp)'),
          ),
        ),
        SizedBox(
          width: 200,
          child: TextField(
            controller: graceDaysCtrl,
            decoration: const InputDecoration(labelText: 'Batas Refund (Hari)'),
          ),
        ),
        SizedBox(
          width: 200,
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
    final toggles = [
      (
        label: 'O1 Finance & Billing',
        desc: 'Tagihan berkala, DP bertahap, & pengeluaran.',
        val: draft.isFinanceActive,
        onChanged: (bool v) => onChanged(draft.copyWith(isFinanceActive: v)),
      ),
      (
        label: 'O2 Maintenance',
        desc: 'Tiket kerusakan fasilitas & jadwal preventif.',
        val: draft.isMaintenanceActive,
        onChanged: (bool v) =>
            onChanged(draft.copyWith(isMaintenanceActive: v)),
      ),
      (
        label: 'O3 Asset & Inventory',
        desc: 'Checklist kondisi perabot tiap unit kamar.',
        val: draft.isInventoryActive,
        onChanged: (bool v) => onChanged(draft.copyWith(isInventoryActive: v)),
      ),
      (
        label: 'O4 Guest Logging',
        desc: 'Pencatatan tamu harian & biaya menginap.',
        val: draft.isGuestActive,
        onChanged: (bool v) => onChanged(draft.copyWith(isGuestActive: v)),
      ),
      (
        label: 'O5 Notification',
        desc: 'Pengingat jatuh tempo & status lewat WhatsApp.',
        val: draft.isNotificationActive,
        onChanged: (bool v) =>
            onChanged(draft.copyWith(isNotificationActive: v)),
      ),
      (
        label: 'O6 AI / MCP Assistant',
        desc: 'Asisten analitik operasional read-only via MCP.',
        val: draft.isAiActive,
        onChanged: (bool v) => onChanged(draft.copyWith(isAiActive: v)),
      ),
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final t in toggles)
          _ToggleCard(
            label: t.label,
            desc: t.desc,
            value: t.val,
            onChanged: t.onChanged,
          ),
      ],
    );
  }
}

class _ToggleCard extends StatelessWidget {
  const _ToggleCard({
    required this.label,
    required this.desc,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String desc;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Container(
      width: 340,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: p.surfaceSubtle,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: value ? p.amber.withValues(alpha: 0.45) : p.border,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(desc, style: TextStyle(fontSize: 11, color: p.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Switch(
            value: value,
            activeTrackColor: p.amber,
            activeThumbColor: Colors.white,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
