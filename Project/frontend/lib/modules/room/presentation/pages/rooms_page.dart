import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/kost_palette.dart';
import '../../../building/presentation/cubit/building_context_cubit.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/app_empty_state.dart';
import '../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../../../shared/presentation/widgets/app_status_badge.dart';
import '../../../shared/presentation/widgets/kost_board_card.dart';
import '../../domain/entities/room.dart';
import '../cubit/room_cubit.dart';

@RoutePage()
class RoomsPage extends StatefulWidget {
  const RoomsPage({super.key});

  @override
  State<RoomsPage> createState() => _RoomsPageState();
}

class _RoomsPageState extends State<RoomsPage> {
  late final RoomCubit _roomCubit;

  @override
  void initState() {
    super.initState();
    _roomCubit = sl<RoomCubit>();
    if (context.read<BuildingContextCubit>().state.activeBuilding != null) {
      _roomCubit.loadAll();
    }
  }

  @override
  void dispose() {
    _roomCubit.close();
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
      value: _roomCubit,
      child: BlocListener<BuildingContextCubit, BuildingContextState>(
        listenWhen: (p, c) => p.activeBuilding?.id != c.activeBuilding?.id,
        listener: (_, state) {
          if (state.activeBuilding != null) _roomCubit.loadAll();
        },
        child: BlocBuilder<RoomCubit, RoomState>(
          builder: (context, state) {
            return AppShellScaffold(
              title: 'Master Kamar & Tipe Kamar',
              activeRouteName: RoomsRoute.name,
              headerFilters: activeBuilding == null
                  ? null
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          KostFilterPill(
                            label: 'Semua Unit',
                            selected: state.statusFilter == null,
                            onTap: () => _roomCubit.applyStatusFilter(null),
                          ),
                          const SizedBox(width: 8),
                          KostFilterPill(
                            label: 'Tersedia',
                            selected: state.statusFilter == 'available',
                            onTap: () =>
                                _roomCubit.applyStatusFilter('available'),
                          ),
                          const SizedBox(width: 8),
                          KostFilterPill(
                            label: 'Perawatan',
                            selected: state.statusFilter == 'under_maintenance',
                            onTap: () => _roomCubit.applyStatusFilter(
                              'under_maintenance',
                            ),
                          ),
                        ],
                      ),
                    ),
              body: activeBuilding == null
                  ? const AppEmptyState(
                      message: 'Pilih atau buat gedung terlebih dahulu.',
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _RoomActionsRow(
                          roomTypes: state.roomTypes,
                          onAddType: () => _showAddTypeDialog(context),
                          onAddRoom: () =>
                              _showAddRoomDialog(context, state.roomTypes),
                        ),
                        const SizedBox(height: 14),
                        if (state.errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              state.errorMessage!,
                              style: TextStyle(color: p.pillRoseFg),
                            ),
                          ),
                        _RoomTypesWrap(roomTypes: state.roomTypes),
                        const SizedBox(height: 20),
                        if (state.isLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 48),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (state.rooms.isEmpty)
                          const AppEmptyState(
                            message: 'Belum ada unit kamar di gedung ini.',
                          )
                        else
                          _RoomGrid(
                            rooms: state.rooms,
                            buildingName: activeBuilding.name,
                            onToggleStatus: (r) async {
                              await _roomCubit.togglePhysicalStatus(r);
                              if (context.mounted) {
                                KostToast.show(
                                  context,
                                  title: 'Status Kamar Diperbarui',
                                  subtitle: 'Kamar ${r.roomNumber} diperbarui.',
                                  tone: KostToastTone.dark,
                                );
                              }
                            },
                          ),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showAddTypeDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final facCtrl = TextEditingController(text: 'AC, WiFi, Kamar Mandi Dalam');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Tipe Kamar'),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Tipe'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: facCtrl,
                decoration: const InputDecoration(
                  labelText: 'Fasilitas (pisahkan dengan koma)',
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
            label: 'Simpan',
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (ok == true) {
      final facilities = facCtrl.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      await _roomCubit.addRoomType(
        name: nameCtrl.text.trim(),
        facilities: facilities,
      );
      if (context.mounted) {
        KostToast.show(
          context,
          title: 'Tipe Kamar Ditambahkan',
          subtitle: nameCtrl.text.trim(),
          tone: KostToastTone.green,
        );
      }
    }
  }

  Future<void> _showAddRoomDialog(
    BuildContext context,
    List<RoomTypeEntity> types,
  ) async {
    if (types.isEmpty) return;
    String selectedTypeId = types.first.id;
    final numCtrl = TextEditingController();
    final floorCtrl = TextEditingController(text: '1');
    final capCtrl = TextEditingController(text: '1');
    final priceCtrl = TextEditingController(text: '1500000.00');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Unit Kamar'),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: selectedTypeId,
                decoration: const InputDecoration(labelText: 'Tipe Kamar'),
                items: [
                  for (final t in types)
                    DropdownMenuItem(value: t.id, child: Text(t.name)),
                ],
                onChanged: (v) {
                  if (v != null) selectedTypeId = v;
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: numCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nomor Kamar (mis. A101)',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: floorCtrl,
                decoration: const InputDecoration(labelText: 'Lantai'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: capCtrl,
                decoration: const InputDecoration(
                  labelText: 'Kapasitas (Orang/Ranjang)',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tarif Dasar Bulanan',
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
            label: 'Simpan',
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _roomCubit.addRoom(
        roomTypeId: selectedTypeId,
        roomNumber: numCtrl.text.trim(),
        floor: int.tryParse(floorCtrl.text) ?? 1,
        capacity: int.tryParse(capCtrl.text) ?? 1,
        basePrice: priceCtrl.text.trim(),
      );
      if (context.mounted) {
        KostToast.show(
          context,
          title: 'Unit Kamar Dibuat',
          subtitle: 'Kamar ${numCtrl.text.trim()} berhasil ditambahkan.',
          tone: KostToastTone.green,
        );
      }
    }
  }
}

class _RoomActionsRow extends StatelessWidget {
  const _RoomActionsRow({
    required this.roomTypes,
    required this.onAddType,
    required this.onAddRoom,
  });

  final List<RoomTypeEntity> roomTypes;
  final VoidCallback onAddType;
  final VoidCallback onAddRoom;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: [
        Text(
          'Tipe Kamar & Daftar Unit',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: p.textPrimary,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton(
              label: 'Tambah Tipe',
              icon: Icons.category_outlined,
              variant: AppButtonVariant.secondary,
              onPressed: onAddType,
            ),
            const SizedBox(width: 10),
            AppButton(
              label: 'Tambah Kamar',
              icon: Icons.add_rounded,
              onPressed: roomTypes.isEmpty ? null : onAddRoom,
            ),
          ],
        ),
      ],
    );
  }
}

class _RoomTypesWrap extends StatelessWidget {
  const _RoomTypesWrap({required this.roomTypes});

  final List<RoomTypeEntity> roomTypes;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    if (roomTypes.isEmpty) {
      return Text(
        'Belum ada tipe kamar. Tambahkan tipe kamar terlebih dahulu sebelum membuat unit.',
        style: TextStyle(color: p.textSecondary),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final t in roomTypes)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: p.border),
            ),
            child: Text(
              '${t.name} (${t.facilities.join(', ')})',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: p.textPrimary,
              ),
            ),
          ),
      ],
    );
  }
}

class _RoomGrid extends StatelessWidget {
  const _RoomGrid({
    required this.rooms,
    required this.buildingName,
    required this.onToggleStatus,
  });

  final List<RoomEntity> rooms;
  final String buildingName;
  final ValueChanged<RoomEntity> onToggleStatus;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        for (final r in rooms)
          SizedBox(
            width: 310,
            child: KostBoardCard(
              onTap: () => _openRoomModal(context, r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: p.iconWell,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.meeting_room_outlined,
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
                              'Kamar ${r.roomNumber}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                              ),
                            ),
                            Text(
                              '${r.roomTypeName} · Lantai ${r.floor}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: p.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppStatusBadge(status: r.physicalStatus),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Divider(color: p.border),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Kapasitas: ${r.capacity} orang',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: p.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Tarif: Rp ${r.basePrice}/bln',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                color: p.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        AppButton(
                          label: r.physicalStatus == 'available'
                              ? 'Set Perawatan'
                              : 'Set Tersedia',
                          variant: AppButtonVariant.secondary,
                          onPressed: () => onToggleStatus(r),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _openRoomModal(BuildContext context, RoomEntity r) {
    final p = context.kost;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Expanded(child: Text('Kamar ${r.roomNumber} — ${r.roomTypeName}')),
            IconButton(
              onPressed: () => Navigator.of(ctx).pop(),
              icon: Icon(Icons.close_rounded, color: p.textSecondary),
            ),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                    Text(
                      buildingName,
                      style: TextStyle(fontSize: 12, color: p.textMuted),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Lantai ${r.floor} · Kapasitas ${r.capacity}'),
                        AppStatusBadge(status: r.physicalStatus),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tarif: Rp ${r.basePrice}/bln',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: r.physicalStatus == 'available'
                    ? 'Set Perawatan'
                    : 'Set Tersedia',
                onPressed: () {
                  Navigator.of(ctx).pop();
                  onToggleStatus(r);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
