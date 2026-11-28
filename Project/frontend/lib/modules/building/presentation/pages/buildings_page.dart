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
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Atur alur pemesanan, uang muka (DP), ketentuan refund, dan modul aktif per gedung.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: p.textSecondary,
                        ),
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
              _PolicySubsectionBox(
                icon: Icons.event_available_outlined,
                title: '1. Aturan Pemesanan & Uang Muka',
                subtitle:
                    'Menentukan cara calon penghuni memesan kamar dan syarat pembayaran awalnya.',
                child: _BookingPolicyGrid(
                  draft: draft,
                  minMonthsCtrl: _minMonthsCtrl,
                  dpAmountCtrl: _dpAmountCtrl,
                  onChanged: (next) => setState(() => _draft = next),
                ),
              ),
              const SizedBox(height: 16),
              _PolicySubsectionBox(
                icon: Icons.receipt_long_outlined,
                title: '2. Aturan Pembatalan & Refund',
                subtitle:
                    'Menentukan batas waktu pengembalian dana dan biaya potongan jika sewa dibatalkan.',
                child: _CancellationPolicyGrid(
                  draft: draft,
                  graceDaysCtrl: _graceDaysCtrl,
                  feeValueCtrl: _feeValueCtrl,
                  onChanged: (next) => setState(() => _draft = next),
                ),
              ),
              const SizedBox(height: 16),
              _PolicySubsectionBox(
                icon: Icons.extension_outlined,
                title:
                    '3. Saklar Modul Opsional (Plug & Play — Uji Skenario A–E)',
                subtitle:
                    'Aktifkan atau matikan modul opsional khusus untuk gedung ${widget.building.name}.',
                child: _ModuleToggleGrid(
                  draft: draft,
                  onChanged: (next) => setState(() => _draft = next),
                ),
              ),
              const SizedBox(height: 18),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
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
            ],
          ),
        );
      },
    );
  }
}

class _PolicyOptionMeta {
  const _PolicyOptionMeta({required this.label, required this.desc});
  final String label;
  final String desc;
}

const Map<String, _PolicyOptionMeta> _bookingPolicyOptions = {
  'ADMIN_ASSIGN_ONLY': _PolicyOptionMeta(
    label: 'Khusus Alokasi Pengelola',
    desc:
        'Calon penghuni tidak bisa pesan sendiri; kamar dialokasikan manual oleh staf.',
  ),
  'SELF_SERVICE_APPROVAL': _PolicyOptionMeta(
    label: 'Pesan Mandiri + Persetujuan Staf',
    desc:
        'Penghuni mengajukan sewa dari katalog dan menunggu persetujuan pengelola.',
  ),
  'SELF_SERVICE_INSTANT': _PolicyOptionMeta(
    label: 'Pesan Mandiri Otomatis (Instan)',
    desc:
        'Pengajuan sewa langsung disetujui otomatis selama kamar masih tersedia.',
  ),
};

const Map<String, _PolicyOptionMeta> _bookingFeeModeOptions = {
  'FULL_MONTH': _PolicyOptionMeta(
    label: 'Bayar Penuh Bulan Pertama',
    desc: 'Penghuni langsung melunasi 100% tarif bulan pertama saat pemesanan.',
  ),
  'FIXED_DP': _PolicyOptionMeta(
    label: 'Uang Muka (DP) Nominal Tetap',
    desc:
        'Penghuni membayar DP tetap di awal untuk mengunci kamar, sisanya sebelum masuk.',
  ),
  'NO_DP': _PolicyOptionMeta(
    label: 'Tanpa DP (Tanpa Bayar Awal)',
    desc:
        'Pemesanan tidak memerlukan uang muka; cocok untuk asrama atau bayar di tempat.',
  ),
};

const Map<String, _PolicyOptionMeta> _cancellationFeeOptions = {
  'NONE': _PolicyOptionMeta(
    label: 'Tanpa Potongan (Refund 100%)',
    desc: 'Dana dikembalikan penuh jika dibatalkan sebelum batas waktu refund.',
  ),
  'PERCENTAGE': _PolicyOptionMeta(
    label: 'Potongan Persentase (%)',
    desc:
        'Biaya pembatalan dihitung berdasarkan persentase dari dana yang telah dibayar.',
  ),
  'FIXED': _PolicyOptionMeta(
    label: 'Potongan Nominal Tetap (Rp)',
    desc: 'Biaya pembatalan dipotong sebesar nominal rupiah tetap.',
  ),
};

const Map<String, _PolicyOptionMeta> _lateCancellationOptions = {
  'FORFEIT': _PolicyOptionMeta(
    label: 'Hangus Otomatis',
    desc:
        'Pembatalan melewati batas waktu refund membuat dana DP/sewa otomatis hangus.',
  ),
  'MANUAL_OVERRIDE': _PolicyOptionMeta(
    label: 'Tinjauan Manual Pengelola',
    desc:
        'Pengelola dapat meninjau dan menentukan besaran pengembalian secara manual.',
  ),
};

class _PolicySubsectionBox extends StatelessWidget {
  const _PolicySubsectionBox({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.surfaceSubtle,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.border),
                ),
                child: Icon(icon, size: 17, color: p.amber),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 11.5, color: p.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _ResponsiveTwoColGrid extends StatelessWidget {
  const _ResponsiveTwoColGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 680) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: 14),
                children[i],
              ],
            ],
          );
        }

        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += 2) {
          final first = children[i];
          final second = i + 1 < children.length ? children[i + 1] : null;
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: first),
                const SizedBox(width: 16),
                Expanded(child: second ?? const SizedBox.shrink()),
              ],
            ),
          );
          if (i + 2 < children.length) {
            rows.add(const SizedBox(height: 14));
          }
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

class _BookingPolicyGrid extends StatelessWidget {
  const _BookingPolicyGrid({
    required this.draft,
    required this.minMonthsCtrl,
    required this.dpAmountCtrl,
    required this.onChanged,
  });

  final BuildingSettingsEntity draft;
  final TextEditingController minMonthsCtrl;
  final TextEditingController dpAmountCtrl;
  final ValueChanged<BuildingSettingsEntity> onChanged;

  @override
  Widget build(BuildContext context) {
    final bookingMeta = _bookingPolicyOptions[draft.bookingPolicy];
    final feeMeta = _bookingFeeModeOptions[draft.bookingFeeMode];
    final isFixedDp = draft.bookingFeeMode == 'FIXED_DP';

    return _ResponsiveTwoColGrid(
      children: [
        _PolicyOptionDropdown(
          label: 'Kebijakan Pemesanan',
          value: draft.bookingPolicy,
          options: _bookingPolicyOptions,
          helperText: bookingMeta?.desc ?? '',
          onChanged: (v) => onChanged(draft.copyWith(bookingPolicy: v)),
        ),
        _PolicyInputField(
          label: 'Minimal Durasi Sewa (Bulan)',
          controller: minMonthsCtrl,
          helperText:
              'Lama kontrak paling singkat yang harus dipilih saat pengajuan.',
        ),
        _PolicyOptionDropdown(
          label: 'Mode Pembayaran Awal (DP)',
          value: draft.bookingFeeMode,
          options: _bookingFeeModeOptions,
          helperText: feeMeta?.desc ?? '',
          onChanged: (v) => onChanged(draft.copyWith(bookingFeeMode: v)),
        ),
        _PolicyInputField(
          label: 'Nominal DP (Rp)',
          controller: dpAmountCtrl,
          enabled: isFixedDp,
          helperText: isFixedDp
              ? 'Besaran uang muka tetap yang dibayarkan saat memesan kamar.'
              : 'Hanya aktif jika Mode Pembayaran Awal menggunakan Uang Muka (DP) Nominal Tetap.',
        ),
      ],
    );
  }
}

class _CancellationPolicyGrid extends StatelessWidget {
  const _CancellationPolicyGrid({
    required this.draft,
    required this.graceDaysCtrl,
    required this.feeValueCtrl,
    required this.onChanged,
  });

  final BuildingSettingsEntity draft;
  final TextEditingController graceDaysCtrl;
  final TextEditingController feeValueCtrl;
  final ValueChanged<BuildingSettingsEntity> onChanged;

  @override
  Widget build(BuildContext context) {
    final cancelMeta = _cancellationFeeOptions[draft.cancellationFeeType];
    final lateMeta = _lateCancellationOptions[draft.lateCancellationPolicy];
    final hasFee = draft.cancellationFeeType != 'NONE';
    final feeLabel = switch (draft.cancellationFeeType) {
      'PERCENTAGE' => 'Persentase Potongan (%)',
      'FIXED' => 'Nominal Potongan (Rp)',
      _ => 'Nilai Potongan',
    };

    return _ResponsiveTwoColGrid(
      children: [
        _PolicyInputField(
          label: 'Batas Waktu Refund (Hari sebelum masuk)',
          controller: graceDaysCtrl,
          helperText:
              'Minimal selisih hari sebelum tanggal masuk agar pembatalan berhak refund.',
        ),
        _PolicyOptionDropdown(
          label: 'Jenis Potongan Pembatalan',
          value: draft.cancellationFeeType,
          options: _cancellationFeeOptions,
          helperText: cancelMeta?.desc ?? '',
          onChanged: (v) => onChanged(draft.copyWith(cancellationFeeType: v)),
        ),
        _PolicyInputField(
          label: feeLabel,
          controller: feeValueCtrl,
          enabled: hasFee,
          helperText: hasFee
              ? (draft.cancellationFeeType == 'PERCENTAGE'
                    ? 'Masukkan angka persentase biaya admin pembatalan (0–100).'
                    : 'Masukkan nominal rupiah yang dipotong saat pembatalan.')
              : 'Tidak ada potongan biaya (refund penuh 100%).',
        ),
        _PolicyOptionDropdown(
          label: 'Kebijakan Pembatalan Terlambat',
          value: draft.lateCancellationPolicy,
          options: _lateCancellationOptions,
          helperText: lateMeta?.desc ?? '',
          onChanged: (v) =>
              onChanged(draft.copyWith(lateCancellationPolicy: v)),
        ),
      ],
    );
  }
}

class _PolicyOptionDropdown extends StatelessWidget {
  const _PolicyOptionDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.helperText,
    required this.onChanged,
  });

  final String label;
  final String value;
  final Map<String, _PolicyOptionMeta> options;
  final String helperText;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final resolvedValue = options.containsKey(value)
        ? value
        : options.keys.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: resolvedValue,
          dropdownColor: p.surface,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: p.textPrimary,
          ),
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: p.surface,
          ),
          items: [
            for (final entry in options.entries)
              DropdownMenuItem(
                value: entry.key,
                child: Text(entry.value.label, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            helperText,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.35,
              color: p.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _PolicyInputField extends StatelessWidget {
  const _PolicyInputField({
    required this.label,
    required this.controller,
    required this.helperText,
    this.enabled = true,
  });

  final String label;
  final TextEditingController controller;
  final String helperText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: enabled ? p.surface : p.surfaceSubtle,
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            helperText,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.35,
              color: enabled ? p.textSecondary : p.textMuted,
            ),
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 900
            ? 3
            : (constraints.maxWidth >= 560 ? 2 : 1);
        final spacing = 12.0;
        final cardWidth =
            (constraints.maxWidth - (spacing * (cols - 1))) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final t in toggles)
              SizedBox(
                width: cardWidth,
                child: _ToggleCard(
                  label: t.label,
                  desc: t.desc,
                  value: t.val,
                  onChanged: t.onChanged,
                ),
              ),
          ],
        );
      },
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: value ? p.amber.withValues(alpha: 0.55) : p.border,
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
