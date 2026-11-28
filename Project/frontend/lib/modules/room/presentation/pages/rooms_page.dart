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
        child: AppShellScaffold(
          title: 'Master Kamar & Tipe Kamar',
          activeRouteName: RoomsRoute.name,
          body: activeBuilding == null
              ? const AppEmptyState(
                  message: 'Pilih atau buat gedung terlebih dahulu.',
                )
              : BlocBuilder<RoomCubit, RoomState>(
                  builder: (context, state) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _RoomActionsRow(
                          roomTypes: state.roomTypes,
                          onAddType: () => _showAddTypeDialog(context),
                          onAddRoom: () =>
                              _showAddRoomDialog(context, state.roomTypes),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (state.errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: Text(
                              state.errorMessage!,
                              style: const TextStyle(color: AppColors.danger),
                            ),
                          ),
                        _RoomTypesWrap(roomTypes: state.roomTypes),
                        const SizedBox(height: AppSpacing.lg),
                        _FilterChips(
                          selected: state.statusFilter,
                          onSelected: _roomCubit.applyStatusFilter,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (state.isLoading)
                          const Center(child: CircularProgressIndicator())
                        else if (state.rooms.isEmpty)
                          const AppEmptyState(
                            message: 'Belum ada unit kamar di gedung ini.',
                          )
                        else
                          _RoomGrid(
                            rooms: state.rooms,
                            onToggleStatus: _roomCubit.togglePhysicalStatus,
                          ),
                      ],
                    );
                  },
                ),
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
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        Text(
          'Tipe Kamar & Daftar Unit',
          style: Theme.of(context).textTheme.titleMedium,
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
            const SizedBox(width: AppSpacing.sm),
            AppButton(
              label: 'Tambah Kamar',
              icon: Icons.add,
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
    if (roomTypes.isEmpty) {
      return const Text(
        'Belum ada tipe kamar. Tambahkan tipe kamar terlebih dahulu sebelum membuat unit.',
        style: TextStyle(color: AppColors.textSecondary),
      );
    }
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final t in roomTypes)
          Chip(
            label: Text('${t.name} (${t.facilities.join(', ')})'),
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.border),
          ),
      ],
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected, required this.onSelected});

  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      children: [
        ChoiceChip(
          label: const Text('Semua'),
          selected: selected == null,
          onSelected: (_) => onSelected(null),
        ),
        ChoiceChip(
          label: const Text('Tersedia'),
          selected: selected == 'available',
          onSelected: (_) => onSelected('available'),
        ),
        ChoiceChip(
          label: const Text('Perawatan'),
          selected: selected == 'under_maintenance',
          onSelected: (_) => onSelected('under_maintenance'),
        ),
      ],
    );
  }
}

class _RoomGrid extends StatelessWidget {
  const _RoomGrid({required this.rooms, required this.onToggleStatus});

  final List<RoomEntity> rooms;
  final ValueChanged<RoomEntity> onToggleStatus;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        for (final r in rooms)
          SizedBox(
            width: 280,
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
                            'Kamar ${r.roomNumber}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        AppStatusBadge(status: r.physicalStatus),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text('${r.roomTypeName} · Lantai ${r.floor}'),
                    Text('Kapasitas: ${r.capacity} orang'),
                    Text('Tarif: Rp ${r.basePrice}/bln'),
                    const SizedBox(height: AppSpacing.sm),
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
            ),
          ),
      ],
    );
  }
}
