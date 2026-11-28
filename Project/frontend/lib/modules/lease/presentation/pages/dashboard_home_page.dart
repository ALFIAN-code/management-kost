import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/kost_palette.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../building/domain/entities/building.dart';
import '../../../building/presentation/cubit/building_context_cubit.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/app_empty_state.dart';
import '../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../../../shared/presentation/widgets/app_stat_card.dart';
import '../../../shared/presentation/widgets/app_status_badge.dart';
import '../../../shared/presentation/widgets/kost_board_card.dart';
import '../../../shared/presentation/widgets/kost_promo_card.dart';
import '../../domain/entities/occupancy.dart';
import '../cubit/dashboard_cubit.dart';

@RoutePage()
class DashboardHomePage extends StatefulWidget {
  const DashboardHomePage({super.key});

  @override
  State<DashboardHomePage> createState() => _DashboardHomePageState();
}

class _DashboardHomePageState extends State<DashboardHomePage> {
  late final DashboardCubit _dashboardCubit;
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    _dashboardCubit = sl<DashboardCubit>();
    _reload();
  }

  @override
  void dispose() {
    _dashboardCubit.close();
    super.dispose();
  }

  void _reload() {
    final user = context.read<AuthBloc>().state.user;
    final activeBuilding = context
        .read<BuildingContextCubit>()
        .state
        .activeBuilding;
    if (user == null) return;
    if (activeBuilding != null &&
        (user.isOwner || user.hasPermission('occupancy:read'))) {
      _dashboardCubit.loadStaffDashboard();
    } else {
      _dashboardCubit.loadResidentSummary();
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeBuilding = context
        .watch<BuildingContextCubit>()
        .state
        .activeBuilding;

    return BlocProvider.value(
      value: _dashboardCubit,
      child: BlocListener<BuildingContextCubit, BuildingContextState>(
        listenWhen: (p, c) => p.activeBuilding?.id != c.activeBuilding?.id,
        listener: (_, _) => _reload(),
        child: BlocBuilder<DashboardCubit, DashboardState>(
          builder: (context, state) {
            final data = state.dashboard;
            final filters = (data != null && activeBuilding != null)
                ? _buildHeaderFilterBar(data)
                : null;

            return AppShellScaffold(
              title: 'Pantau Hunian',
              activeRouteName: DashboardHomeRoute.name,
              headerFilters: filters,
              body: DashboardHomeBody(
                onRefresh: _reload,
                statusFilter: _statusFilter,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderFilterBar(OccupancyDashboardData data) {
    final reserved = data.units.where((u) => _bucketOf(u) == 'reserved').length;
    final occupied = data.units.where((u) => _bucketOf(u) == 'occupied').length;
    final available = data.units
        .where((u) => _bucketOf(u) == 'available')
        .length;
    final maintenance = data.units
        .where((u) => _bucketOf(u) == 'maintenance')
        .length;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          KostFilterPill(
            label: 'Semua',
            count: data.units.length,
            selected: _statusFilter == 'all',
            onTap: () => setState(() => _statusFilter = 'all'),
          ),
          const SizedBox(width: 8),
          KostFilterPill(
            label: 'Dipesan / Menunggu',
            count: reserved,
            selected: _statusFilter == 'reserved',
            onTap: () => setState(() => _statusFilter = 'reserved'),
          ),
          const SizedBox(width: 8),
          KostFilterPill(
            label: 'Terisi Aktif',
            count: occupied,
            selected: _statusFilter == 'occupied',
            onTap: () => setState(() => _statusFilter = 'occupied'),
          ),
          const SizedBox(width: 8),
          KostFilterPill(
            label: 'Siap Huni',
            count: available,
            selected: _statusFilter == 'available',
            onTap: () => setState(() => _statusFilter = 'available'),
          ),
          if (maintenance > 0) ...[
            const SizedBox(width: 8),
            KostFilterPill(
              label: 'Perawatan',
              count: maintenance,
              selected: _statusFilter == 'maintenance',
              onTap: () => setState(() => _statusFilter = 'maintenance'),
            ),
          ],
        ],
      ),
    );
  }
}

String _bucketOf(DashboardRoomUnit u) {
  if (u.physicalStatus == 'under_maintenance' ||
      u.occupancyState == 'under_maintenance') {
    return 'maintenance';
  }
  return switch (u.occupancyState.toLowerCase()) {
    'reserved' || 'pending_approval' || 'pending_payment' => 'reserved',
    'occupied' || 'active' => 'occupied',
    _ => 'available',
  };
}

String _formatShortRp(String raw) {
  final val = double.tryParse(raw) ?? 0;
  if (val >= 1000000) {
    final m = (val / 1000000).toStringAsFixed(2);
    return 'Rp ${m.replaceAll(RegExp(r'\.?0+$'), '')}jt';
  }
  return 'Rp ${val.toStringAsFixed(0)}';
}

class DashboardHomeBody extends StatelessWidget {
  const DashboardHomeBody({
    super.key,
    required this.onRefresh,
    this.statusFilter = 'all',
  });

  final VoidCallback onRefresh;
  final String statusFilter;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;
    final activeBuilding = context
        .watch<BuildingContextCubit>()
        .state
        .activeBuilding;

    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 64),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (state.errorMessage != null) {
          return AppEmptyState(
            message: state.errorMessage!,
            icon: Icons.error_outline_rounded,
            onRetry: onRefresh,
          );
        }
        if (state.dashboard != null && activeBuilding != null) {
          return _StaffDashboardView(
            building: activeBuilding,
            data: state.dashboard!,
            statusFilter: statusFilter,
          );
        }
        return _ResidentSummaryView(
          userName: user?.name ?? '-',
          occupancies: state.myOccupancies,
        );
      },
    );
  }
}

class _StaffDashboardView extends StatelessWidget {
  const _StaffDashboardView({
    required this.building,
    required this.data,
    required this.statusFilter,
  });

  final BuildingEntity building;
  final OccupancyDashboardData data;
  final String statusFilter;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final s = data.summary;
    final isWide = MediaQuery.sizeOf(context).width >= 1024;

    final reservedUnits = data.units
        .where((u) => _bucketOf(u) == 'reserved')
        .toList();
    final occupiedUnits = data.units
        .where((u) => _bucketOf(u) == 'occupied')
        .toList();
    final availableUnits = data.units
        .where((u) => _bucketOf(u) == 'available')
        .toList();
    final maintenanceUnits = data.units
        .where((u) => _bucketOf(u) == 'maintenance')
        .toList();

    bool showCol(String col) => statusFilter == 'all' || statusFilter == col;

    final columns = <Widget>[
      if (showCol('reserved'))
        _KanbanColumn(
          title: 'Menunggu / Dipesan',
          dotColor: p.pillAmberFg,
          emptyText: 'Semua pengajuan terproses',
          children: [for (final u in reservedUnits) _buildUnitCard(context, u)],
        ),
      if (showCol('occupied'))
        _KanbanColumn(
          title: 'Terisi Aktif',
          dotColor: p.pillBlueFg,
          emptyText: 'Belum ada penghuni aktif',
          children: [for (final u in occupiedUnits) _buildUnitCard(context, u)],
        ),
      if (showCol('available'))
        _KanbanColumn(
          title: 'Kamar Siap Huni',
          dotColor: p.pillGreenFg,
          emptyText: 'Seluruh unit terisi',
          children: [
            if (availableUnits.isNotEmpty)
              _buildUnitCard(context, availableUnits.first),
            KostPromoCard(
              title: 'Atur Kebijakan & Saklar Modul KostFlow',
              subtitle:
                  'Kelola DP, durasi minimal, dan modul opsional untuk ${building.name}.',
              ctaLabel: 'Kelola Gedung',
              onTap: () {
                if (Router.maybeOf(context) != null) {
                  context.router.replaceAll([const BuildingsRoute()]);
                }
              },
            ),
            for (final u in availableUnits.skip(1)) _buildUnitCard(context, u),
          ],
        ),
      if (maintenanceUnits.isNotEmpty && showCol('maintenance'))
        _KanbanColumn(
          title: 'Dalam Perawatan',
          dotColor: p.pillRoseFg,
          emptyText: 'Tidak ada kamar perawatan',
          children: [
            for (final u in maintenanceUnits) _buildUnitCard(context, u),
          ],
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ringkasan Gedung ${building.name}',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: p.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            AppStatCard(
              label: 'Total Kamar',
              value: '${s.totalRooms}',
              icon: Icons.meeting_room_outlined,
              accentColor: p.textPrimary,
            ),
            AppStatCard(
              label: 'Terisi (Active)',
              value: '${s.occupiedRooms}',
              icon: Icons.person_pin_circle_outlined,
              accentColor: p.pillBlueFg,
            ),
            AppStatCard(
              label: 'Dipesan (Reserved)',
              value: '${s.reservedRooms}',
              icon: Icons.bookmark_added_outlined,
              accentColor: p.pillAmberFg,
            ),
            AppStatCard(
              label: 'Tersedia',
              value: '${s.availableRooms}',
              icon: Icons.check_circle_outline_rounded,
              accentColor: p.pillGreenFg,
            ),
            AppStatCard(
              label: 'Okupansi',
              value: '${s.occupancyRate}%',
              icon: Icons.pie_chart_outline_rounded,
              accentColor: p.amber,
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Denah Status Unit Kamar',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: p.textSecondary,
          ),
        ),
        const SizedBox(height: 14),
        if (data.units.isEmpty)
          const AppEmptyState(message: 'Belum ada unit kamar pada gedung ini.')
        else if (isWide && columns.length >= 2)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < columns.length; i++) ...[
                Expanded(child: columns[i]),
                if (i < columns.length - 1) const SizedBox(width: 20),
              ],
            ],
          )
        else
          Column(
            children: [
              for (final col in columns) ...[col, const SizedBox(height: 20)],
            ],
          ),
      ],
    );
  }

  Widget _buildUnitCard(BuildContext context, DashboardRoomUnit unit) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: _UnitTile(
        buildingCode: building.code,
        buildingName: building.name,
        unit: unit,
        onTap: () => _openUnitDetailModal(context, unit),
      ),
    );
  }

  void _openUnitDetailModal(BuildContext context, DashboardRoomUnit unit) {
    final p = context.kost;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(24, 22, 16, 16),
        contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        title: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${building.name} · Lantai ${unit.floor}',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: p.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Kamar ${unit.roomNumber} — ${unit.roomTypeName}',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(ctx).pop(),
              icon: Icon(Icons.close_rounded, color: p.textSecondary),
            ),
          ],
        ),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _ModalMetaBox(
                      label: 'Tarif Bulanan',
                      value: 'Rp ${unit.basePrice}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ModalMetaBox(
                      label: 'Kapasitas Terisi',
                      value: '${unit.activeSlots} / ${unit.capacity} Slot',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.surfaceSubtle,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: p.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Status Unit',
                          style: TextStyle(fontSize: 12, color: p.textMuted),
                        ),
                        AppStatusBadge(status: unit.occupancyState),
                      ],
                    ),
                    if (unit.occupants.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Divider(color: p.border),
                      const SizedBox(height: 10),
                      for (final occ in unit.occupants)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Text(
                                  occ.residentName ??
                                      occ.residentEmail ??
                                      'Penghuni',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: p.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${occ.startDate} → ${occ.endDate} (${occ.status})',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ] else ...[
                      const SizedBox(height: 10),
                      Text(
                        'Belum ada penghuni aktif atau pengajuan berjalan pada unit ini.',
                        style: TextStyle(fontSize: 12, color: p.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Lihat Kontrak Sewa',
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        if (Router.maybeOf(context) != null) {
                          context.router.replaceAll([const OccupanciesRoute()]);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  AppButton(
                    label: 'Kelola Kamar',
                    variant: AppButtonVariant.secondary,
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      if (Router.maybeOf(context) != null) {
                        context.router.replaceAll([const RoomsRoute()]);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModalMetaBox extends StatelessWidget {
  const _ModalMetaBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surfaceSubtle,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: p.textMuted)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: p.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _KanbanColumn extends StatelessWidget {
  const _KanbanColumn({
    required this.title,
    required this.dotColor,
    required this.emptyText,
    required this.children,
  });

  final String title;
  final Color dotColor;
  final String emptyText;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: p.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (children.isEmpty)
          AppEmptyState(message: emptyText, icon: Icons.check_circle_outline)
        else
          ...children,
      ],
    );
  }
}

class _UnitTile extends StatelessWidget {
  const _UnitTile({
    required this.buildingCode,
    required this.buildingName,
    required this.unit,
    required this.onTap,
  });

  final String buildingCode;
  final String buildingName;
  final DashboardRoomUnit unit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final firstOccupant = unit.occupants.isNotEmpty
        ? unit.occupants.first
        : null;
    final bucket = _bucketOf(unit);
    final (secBg, secFg, secLabel) = switch (bucket) {
      'reserved' => (p.pillAmberBg, p.pillAmberFg, 'BK'),
      'occupied' => (p.pillBlueBg, p.pillBlueFg, 'OK'),
      'maintenance' => (p.pillRoseBg, p.pillRoseFg, 'MT'),
      _ => (p.pillGreenBg, p.pillGreenFg, 'L${unit.floor}'),
    };
    final shortCode = buildingCode.isNotEmpty
        ? buildingCode.substring(buildingCode.length - 1)
        : 'G';

    return KostBoardCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: p.iconWell,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.door_front_door_outlined,
                  size: 18,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      unit.roomNumber,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                    Text(
                      '${unit.roomTypeName} · Lt ${unit.floor}',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: p.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AppStatusBadge(status: unit.occupancyState),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Divider(color: p.border),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Penghuni',
                      style: TextStyle(fontSize: 11, color: p.textMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      firstOccupant != null
                          ? '${firstOccupant.residentName ?? 'Penghuni'} (${firstOccupant.status})'
                          : 'Kosong',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: p.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      firstOccupant != null ? 'Slot Terisi' : 'Tarif/Bln',
                      style: TextStyle(fontSize: 11, color: p.textMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      firstOccupant != null
                          ? '${unit.activeSlots}/${unit.capacity}'
                          : _formatShortRp(unit.basePrice),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: p.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Gedung',
                    style: TextStyle(fontSize: 11, color: p.textMuted),
                  ),
                  const SizedBox(height: 3),
                  KostDualBadge(
                    primaryCode: shortCode,
                    secondaryLabel: secLabel,
                    secondaryBg: secBg,
                    secondaryFg: secFg,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResidentSummaryView extends StatelessWidget {
  const _ResidentSummaryView({
    required this.userName,
    required this.occupancies,
  });

  final String userName;
  final List<OccupancyEntity> occupancies;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 20,
          runSpacing: 20,
          children: [
            SizedBox(
              width: 440,
              child: KostBoardCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, $userName',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Jelajahi katalog gedung dan kamar tersedia untuk mengajukan penyewaan kamar secara langsung.',
                      style: TextStyle(fontSize: 13, color: p.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: 'Lihat Katalog & Pesan Kamar',
                      icon: Icons.bedroom_parent_outlined,
                      onPressed: () {
                        if (Router.maybeOf(context) != null) {
                          context.router.replaceAll([
                            const CatalogBookingRoute(),
                          ]);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 360,
              child: KostPromoCard(
                title: 'Pemesanan Kamar Anti-Bentrok',
                subtitle:
                    'Pilih unit, lihat kebijakan gedung, dan ajukan sewa secara real-time.',
                ctaLabel: 'Buka Katalog',
                onTap: () {
                  if (Router.maybeOf(context) != null) {
                    context.router.replaceAll([const CatalogBookingRoute()]);
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Kontrak Hunian Saya (${occupancies.length})',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        if (occupancies.isEmpty)
          const AppEmptyState(message: 'Anda belum memiliki kontrak hunian.')
        else
          for (final occ in occupancies)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: KostBoardCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Periode: ${occ.startDate} s/d ${occ.endDate}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tarif disepakati: Rp ${occ.agreedPrice}/bln',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: p.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    AppStatusBadge(status: occ.status),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
