import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/kost_palette.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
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
    _loadForCurrentRole();
  }

  bool get _isStaff {
    final user = context.read<AuthBloc>().state.user;
    return user != null &&
        (user.isOwner || user.hasPermission('occupancy:read'));
  }

  void _loadForCurrentRole() {
    final active = context.read<BuildingContextCubit>().state.activeBuilding;
    if (_isStaff && active != null) {
      _cubit.load(myOnly: false);
    } else if (!_isStaff) {
      _cubit.load(myOnly: true);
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
    final user = context.watch<AuthBloc>().state.user;
    final isStaff =
        user != null && (user.isOwner || user.hasPermission('occupancy:read'));
    final canApprove =
        user != null &&
        (user.isOwner || user.hasPermission('occupancy:approve'));
    final canAssign =
        user != null &&
        (user.isOwner || user.hasPermission('occupancy:assign'));
    final activeBuilding = context
        .watch<BuildingContextCubit>()
        .state
        .activeBuilding;

    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<BuildingContextCubit, BuildingContextState>(
        listenWhen: (prev, curr) =>
            prev.activeBuilding?.id != curr.activeBuilding?.id,
        listener: (_, bState) {
          if (isStaff && bState.activeBuilding != null) {
            _cubit.load(myOnly: false);
          } else if (!isStaff) {
            _cubit.load(myOnly: true);
          }
        },
        child: BlocConsumer<OccupancyCubit, OccupancyListState>(
          listener: (context, state) {
            if (state.successMessage != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.successMessage!)));
            }
          },
          builder: (context, state) {
            final needsBuilding = isStaff && activeBuilding == null;

            return AppShellScaffold(
              title: isStaff
                  ? 'Manajemen Kontrak Sewa & Hunian'
                  : 'Kontrak Sewa Saya',
              activeRouteName: OccupanciesRoute.name,
              headerActions: isStaff && canAssign && activeBuilding != null
                  ? AppButton(
                      label: '+ Alokasi Manual',
                      icon: Icons.person_add_alt_1_outlined,
                      onPressed: () =>
                          _showManualAssignDialog(context, activeBuilding.id),
                    )
                  : (!isStaff
                        ? AppButton(
                            label: 'Jelajahi Kamar',
                            icon: Icons.bedroom_parent_outlined,
                            variant: AppButtonVariant.secondary,
                            onPressed: () {
                              if (Router.maybeOf(context) != null) {
                                context.router.navigate(const RoomsRoute());
                              }
                            },
                          )
                        : null),
              headerFilters: needsBuilding
                  ? null
                  : _StatusFilterBar(
                      selected: state.statusFilter,
                      onSelect: (s) => _cubit.load(status: s, myOnly: !isStaff),
                    ),
              body: needsBuilding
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
                                    isStaff: isStaff,
                                    canApprove: canApprove,
                                    canAssign: canAssign,
                                    onOpenRoom: () {
                                      if (Router.maybeOf(context) != null) {
                                        context.router.navigate(
                                          RoomDetailRoute(
                                            roomId: occ.roomId,
                                            buildingId: isStaff
                                                ? null
                                                : occ.buildingId,
                                          ),
                                        );
                                      }
                                    },
                                    onAction: (action) =>
                                        _cubit.runAction(occ.id, action),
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

  Future<void> _showManualAssignDialog(
    BuildContext context,
    String buildingId,
  ) async {
    await _cubit.loadManualAssignOptions();
    if (!context.mounted) return;
    final rooms = _cubit.state.rooms;
    final users = _cubit.state.users;
    if (rooms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada kamar berstatus tersedia pada gedung ini.'),
        ),
      );
      return;
    }

    String selectedRoomId = rooms.first.id;
    String? selectedUserId = users.isNotEmpty ? users.first.id : null;
    final now = DateTime.now();
    final startCtrl = TextEditingController(
      text:
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    );
    final durationCtrl = TextEditingController(text: '1');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Alokasi Penghuni Manual'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedRoomId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Unit Kamar'),
                items: [
                  for (final r in rooms)
                    DropdownMenuItem(
                      value: r.id,
                      child: Text(
                        'Kamar ${r.roomNumber} (${r.roomTypeName}) · Rp ${r.basePrice}',
                      ),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) selectedRoomId = v;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedUserId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Penghuni'),
                items: [
                  for (final u in users)
                    DropdownMenuItem(
                      value: u.id,
                      child: Text('${u.name} (${u.email})'),
                    ),
                ],
                onChanged: (v) => selectedUserId = v,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: startCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Mulai (YYYY-MM-DD)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: durationCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Durasi (bulan)',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Simpan Alokasi'),
          ),
        ],
      ),
    );

    if (ok != true || selectedUserId == null) return;
    await _cubit.createManualOccupancy(
      buildingId: buildingId,
      roomId: selectedRoomId,
      startDate: startCtrl.text.trim(),
      durationMonths: int.tryParse(durationCtrl.text.trim()) ?? 1,
      primaryUserId: selectedUserId!,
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
    ('pending_payment', 'Menunggu Bayar'),
    ('reserved', 'Dipesan'),
    ('active', 'Aktif'),
    ('checked_out', 'Selesai'),
    ('cancelled', 'Dibatalkan'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final entry in _statuses)
          InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => onSelect(entry.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected == entry.$1 ? p.navActiveBg : p.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: selected == entry.$1 ? p.navActiveBg : p.border,
                ),
              ),
              child: Text(
                entry.$2,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected == entry.$1 ? p.navActiveFg : p.textSecondary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _OccupancyCard extends StatelessWidget {
  const _OccupancyCard({
    required this.occupancy,
    required this.isStaff,
    required this.canApprove,
    required this.canAssign,
    required this.onOpenRoom,
    required this.onAction,
  });

  final OccupancyEntity occupancy;
  final bool isStaff;
  final bool canApprove;
  final bool canAssign;
  final VoidCallback onOpenRoom;
  final ValueChanged<OccupancyTransitionAction> onAction;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final roomLabel = occupancy.roomNumber != null
        ? 'Kamar ${occupancy.roomNumber}${occupancy.roomTypeName != null ? ' · ${occupancy.roomTypeName}' : ''}'
        : 'Kamar ${occupancy.roomId.substring(0, occupancy.roomId.length > 8 ? 8 : occupancy.roomId.length)}';
    final residentLabel =
        occupancy.residentName ??
        'ID Penghuni: ${occupancy.primaryUserId.substring(0, occupancy.primaryUserId.length > 8 ? 8 : occupancy.primaryUserId.length)}';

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
                    InkWell(
                      onTap: onOpenRoom,
                      child: Text(
                        roomLabel,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '$residentLabel · ${occupancy.startDate} → ${occupancy.endDate}',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: p.textSecondary),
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
                    'Rp ${occupancy.agreedPrice}/bln',
                    style: TextStyle(
                      fontSize: 13.5,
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
    if (!isStaff) {
      if (status == 'pending_approval' ||
          status == 'pending_payment' ||
          status == 'reserved') {
        return [
          AppButton(
            label: 'Batalkan',
            variant: AppButtonVariant.secondary,
            onPressed: () => onAction(OccupancyTransitionAction.cancel),
          ),
        ];
      }
      return const [];
    }

    return switch (status) {
      'pending_approval' => [
        if (canApprove) ...[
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
      ],
      'pending_payment' => [
        AppButton(
          label: 'Batalkan',
          variant: AppButtonVariant.secondary,
          onPressed: () => onAction(OccupancyTransitionAction.cancel),
        ),
      ],
      'reserved' => [
        if (canAssign)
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
        if (canAssign)
          AppButton(
            label: 'Check-out',
            onPressed: () => onAction(OccupancyTransitionAction.checkOut),
          ),
      ],
      _ => const [],
    };
  }
}
