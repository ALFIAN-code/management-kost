import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/kost_palette.dart';
import '../../../building/presentation/cubit/building_context_cubit.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/app_empty_state.dart';
import '../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../../../shared/presentation/widgets/app_status_badge.dart';
import '../../../shared/presentation/widgets/kost_board_card.dart';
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
    final p = context.kost;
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
        child: BlocBuilder<OccupancyCubit, OccupancyListState>(
          builder: (context, state) {
            return AppShellScaffold(
              title: 'Manajemen Kontrak Sewa & Hunian',
              activeRouteName: OccupanciesRoute.name,
              headerFilters: activeBuilding == null
                  ? null
                  : _StatusFilterBar(
                      selected: state.statusFilter,
                      onSelect: (s) => _cubit.load(status: s),
                    ),
              body: activeBuilding == null
                  ? const AppEmptyState(
                      message: 'Pilih gedung terlebih dahulu.',
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (state.errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              state.errorMessage!,
                              style: TextStyle(color: p.pillRoseFg),
                            ),
                          ),
                        if (state.isLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 48),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (state.items.isEmpty)
                          const AppEmptyState(
                            message: 'Tidak ada kontrak sewa pada filter ini.',
                          )
                        else
                          Wrap(
                            spacing: 16,
                            runSpacing: 16,
                            children: [
                              for (final occ in state.items)
                                SizedBox(
                                  width: 480,
                                  child: _OccupancyCard(
                                    occupancy: occ,
                                    onAction: (action) async {
                                      await _cubit.runAction(occ.id, action);
                                      if (context.mounted) {
                                        KostToast.show(
                                          context,
                                          title: 'Status Kontrak Diperbarui',
                                          subtitle:
                                              'Transisi ${action.name} dijalankan.',
                                          tone: KostToastTone.green,
                                        );
                                      }
                                    },
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}

class _StatusFilterBar extends StatelessWidget {
  const _StatusFilterBar({required this.selected, required this.onSelect});

  final String? selected;
  final ValueChanged<String?> onSelect;

  static const _statuses = <(String?, String)>[
    (null, 'Semua'),
    ('pending_approval', 'Menunggu Persetujuan'),
    ('pending_payment', 'Menunggu Pembayaran'),
    ('reserved', 'Dipesan'),
    ('active', 'Aktif'),
    ('completed', 'Selesai'),
    ('cancelled', 'Dibatalkan'),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final item in _statuses) ...[
            KostFilterPill(
              label: item.$2,
              selected: selected == item.$1,
              onTap: () => onSelect(item.$1),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _OccupancyCard extends StatelessWidget {
  const _OccupancyCard({required this.occupancy, required this.onAction});

  final OccupancyEntity occupancy;
  final ValueChanged<OccupancyTransitionAction> onAction;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return KostBoardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: p.iconWell,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.assignment_turned_in_outlined,
                  size: 18,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Periode: ${occupancy.startDate} → ${occupancy.endDate}',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                    Text(
                      'ID: ${occupancy.id.substring(0, occupancy.id.length > 8 ? 8 : occupancy.id.length)}',
                      style: TextStyle(fontSize: 11, color: p.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AppStatusBadge(status: occupancy.status),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Divider(color: p.border),
          ),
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
                    'Tarif Disepakati',
                    style: TextStyle(fontSize: 11, color: p.textMuted),
                  ),
                  Text(
                    'Tarif disepakati: Rp ${occupancy.agreedPrice}/bln',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: p.textPrimary,
                    ),
                  ),
                ],
              ),
              Wrap(spacing: 8, children: _actionsForStatus(occupancy.status)),
            ],
          ),
        ],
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
          variant: AppButtonVariant.danger,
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
