import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../building/presentation/cubit/building_context_cubit.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/app_empty_state.dart';
import '../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../../../shared/presentation/widgets/app_status_badge.dart';
import '../../domain/entities/occupancy.dart';
import '../../domain/usecases/transition_occupancy_usecase.dart';
import '../cubit/occupancy_cubit.dart';

@RoutePage()
class OccupanciesPage extends StatefulWidget {
  const OccupanciesPage({super.key});

  @override
  State<OccupanciesPage> createState() => _OccupanciesPageState();
}

class _OccupanciesPageState extends State<OccupanciesPage> {
  late final OccupancyCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<OccupancyCubit>();
    if (context.read<BuildingContextCubit>().state.activeBuilding != null) {
      _cubit.load();
    }
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeBuilding = context
        .watch<BuildingContextCubit>()
        .state
        .activeBuilding;

    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<BuildingContextCubit, BuildingContextState>(
        listenWhen: (p, c) => p.activeBuilding?.id != c.activeBuilding?.id,
        listener: (_, state) {
          if (state.activeBuilding != null) _cubit.load();
        },
        child: AppShellScaffold(
          title: 'Manajemen Kontrak Sewa & Hunian',
          activeRouteName: OccupanciesRoute.name,
          body: activeBuilding == null
              ? const AppEmptyState(message: 'Pilih gedung terlebih dahulu.')
              : BlocBuilder<OccupancyCubit, OccupancyListState>(
                  builder: (context, state) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _StatusFilterBar(
                          selected: state.statusFilter,
                          onSelect: (s) => _cubit.load(status: s),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (state.errorMessage != null)
                          Text(
                            state.errorMessage!,
                            style: const TextStyle(color: AppColors.danger),
                          ),
                        if (state.isLoading)
                          const Center(child: CircularProgressIndicator())
                        else if (state.items.isEmpty)
                          const AppEmptyState(
                            message: 'Tidak ada kontrak sewa pada filter ini.',
                          )
                        else
                          for (final occ in state.items)
                            _OccupancyCard(
                              occupancy: occ,
                              onAction: (action) =>
                                  _cubit.runAction(occ.id, action),
                            ),
                      ],
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _StatusFilterBar extends StatelessWidget {
  const _StatusFilterBar({required this.selected, required this.onSelect});

  final String? selected;
  final ValueChanged<String?> onSelect;

  static const _statuses = <String?>[
    null,
    'pending_approval',
    'pending_payment',
    'reserved',
    'active',
    'completed',
    'cancelled',
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        for (final s in _statuses)
          ChoiceChip(
            label: Text(s ?? 'Semua'),
            selected: selected == s,
            onSelected: (_) => onSelect(s),
          ),
      ],
    );
  }
}

class _OccupancyCard extends StatelessWidget {
  const _OccupancyCard({required this.occupancy, required this.onAction});

  final OccupancyEntity occupancy;
  final ValueChanged<OccupancyTransitionAction> onAction;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Periode: ${occupancy.startDate} → ${occupancy.endDate}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppStatusBadge(status: occupancy.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text('Tarif disepakati: Rp ${occupancy.agreedPrice}/bln'),
              ],
            ),
            Wrap(
              spacing: AppSpacing.sm,
              children: _actionsForStatus(occupancy.status),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _actionsForStatus(String status) {
    return switch (status) {
      'pending_approval' => [
        AppButton(
          label: 'Setujui',
          onPressed: () => onAction(OccupancyTransitionAction.approve),
        ),
        AppButton(
          label: 'Tolak',
          variant: AppButtonVariant.secondary,
          onPressed: () => onAction(OccupancyTransitionAction.reject),
        ),
      ],
      'pending_payment' => [
        AppButton(
          label: 'Batalkan',
          variant: AppButtonVariant.secondary,
          onPressed: () => onAction(OccupancyTransitionAction.cancel),
        ),
      ],
      'reserved' => [
        AppButton(
          label: 'Check-in',
          onPressed: () => onAction(OccupancyTransitionAction.checkIn),
        ),
        AppButton(
          label: 'Batalkan',
          variant: AppButtonVariant.secondary,
          onPressed: () => onAction(OccupancyTransitionAction.cancel),
        ),
      ],
      'active' => [
        AppButton(
          label: 'Check-out',
          onPressed: () => onAction(OccupancyTransitionAction.checkOut),
        ),
      ],
      _ => const [],
    };
  }
}
