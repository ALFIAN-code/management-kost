import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../building/presentation/cubit/building_context_cubit.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/app_empty_state.dart';
import '../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../../../shared/presentation/widgets/app_stat_card.dart';
import '../../../shared/presentation/widgets/app_status_badge.dart';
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
    return BlocProvider.value(
      value: _dashboardCubit,
      child: BlocListener<BuildingContextCubit, BuildingContextState>(
        listenWhen: (p, c) => p.activeBuilding?.id != c.activeBuilding?.id,
        listener: (_, _) => _reload(),
        child: AppShellScaffold(
          title: 'Dashboard Monitoring Hunian',
          activeRouteName: DashboardHomeRoute.name,
          body: DashboardHomeBody(onRefresh: _reload),
        ),
      ),
    );
  }
}

class DashboardHomeBody extends StatelessWidget {
  const DashboardHomeBody({super.key, required this.onRefresh});

  final VoidCallback onRefresh;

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
          return const Center(child: CircularProgressIndicator());
        }
        if (state.errorMessage != null) {
          return AppEmptyState(
            message: state.errorMessage!,
            icon: Icons.error_outline,
            onRetry: onRefresh,
          );
        }
        if (state.dashboard != null && activeBuilding != null) {
          return _StaffDashboardView(
            buildingName: activeBuilding.name,
            data: state.dashboard!,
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
  const _StaffDashboardView({required this.buildingName, required this.data});

  final String buildingName;
  final OccupancyDashboardData data;

  @override
  Widget build(BuildContext context) {
    final s = data.summary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ringkasan Gedung $buildingName',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            AppStatCard(
              label: 'Total Kamar',
              value: '${s.totalRooms}',
              icon: Icons.meeting_room_outlined,
            ),
            AppStatCard(
              label: 'Terisi (Active)',
              value: '${s.occupiedRooms}',
              icon: Icons.person_pin_circle_outlined,
              accentColor: AppColors.primaryDark,
            ),
            AppStatCard(
              label: 'Dipesan (Reserved)',
              value: '${s.reservedRooms}',
              icon: Icons.bookmark_added_outlined,
              accentColor: AppColors.warning,
            ),
            AppStatCard(
              label: 'Tersedia',
              value: '${s.availableRooms}',
              icon: Icons.check_circle_outline,
              accentColor: AppColors.success,
            ),
            AppStatCard(
              label: 'Okupansi',
              value: '${s.occupancyRate}%',
              icon: Icons.pie_chart_outline,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Denah Status Unit Kamar',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        if (data.units.isEmpty)
          const AppEmptyState(message: 'Belum ada unit kamar pada gedung ini.')
        else
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [for (final unit in data.units) _UnitTile(unit: unit)],
          ),
      ],
    );
  }
}

class _UnitTile extends StatelessWidget {
  const _UnitTile({required this.unit});

  final DashboardRoomUnit unit;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      unit.roomNumber,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  AppStatusBadge(status: unit.occupancyState),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text('${unit.roomTypeName} · Lt ${unit.floor}'),
              Text('Slot terisi: ${unit.activeSlots}/${unit.capacity}'),
              if (unit.occupants.isNotEmpty) ...[
                const Divider(height: AppSpacing.md),
                for (final occ in unit.occupants)
                  Text(
                    '• ${occ.residentName ?? 'Penghuni'} (${occ.status})',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ],
          ),
        ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, $userName',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'Jelajahi katalog gedung dan kamar tersedia untuk mengajukan penyewaan kamar.',
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: 'Lihat Katalog & Pesan Kamar',
                  icon: Icons.bedroom_parent_outlined,
                  onPressed: () =>
                      context.router.replaceAll([const CatalogBookingRoute()]),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Kontrak Hunian Saya (${occupancies.length})',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (occupancies.isEmpty)
          const AppEmptyState(message: 'Anda belum memiliki kontrak hunian.')
        else
          for (final occ in occupancies)
            Card(
              child: ListTile(
                title: Text('Periode: ${occ.startDate} s/d ${occ.endDate}'),
                subtitle: Text('Tarif disepakati: Rp ${occ.agreedPrice}/bln'),
                trailing: AppStatusBadge(status: occ.status),
              ),
            ),
      ],
    );
  }
}
