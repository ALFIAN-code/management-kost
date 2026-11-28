import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/kost_palette.dart';
import '../../../../core/utils/asset_url.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../building/domain/entities/building.dart';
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
  late final RoomCubit _cubit;
  final _searchCtrl = TextEditingController();
  int _tabIndex = 0; // 0 = Daftar Kamar, 1 = Tipe Kamar

  @override
  void initState() {
    super.initState();
    _cubit = sl<RoomCubit>();
    _loadForCurrentRole();
  }

  bool get _canReadStaff {
    final user = context.read<AuthBloc>().state.user;
    return user != null && (user.isOwner || user.hasPermission('room:read'));
  }

  void _loadForCurrentRole() {
    final active = context.read<BuildingContextCubit>().state.activeBuilding;
    if (_canReadStaff && active != null) {
      _cubit.loadAll();
    } else if (!_canReadStaff) {
      _cubit.loadCatalog(buildingId: active?.id);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final user = context.watch<AuthBloc>().state.user;
    final canReadStaff =
        user != null && (user.isOwner || user.hasPermission('room:read'));
    final canWrite =
        user != null && (user.isOwner || user.hasPermission('room:write'));
    final canDelete =
        user != null && (user.isOwner || user.hasPermission('room:delete'));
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
          if (canReadStaff && bState.activeBuilding != null) {
            _cubit.loadAll();
          } else if (!canReadStaff) {
            _cubit.loadCatalog(buildingId: bState.activeBuilding?.id);
          }
        },
        child: BlocBuilder<RoomCubit, RoomState>(
          builder: (context, state) {
            final isCatalog = state.isCatalogMode || !canReadStaff;
            final showMissingBuilding = canReadStaff && activeBuilding == null;

            return AppShellScaffold(
              title: isCatalog ? 'Katalog & Pilih Kamar' : 'Manajemen Kamar',
              activeRouteName: RoomsRoute.name,
              headerActions: canWrite && activeBuilding != null
                  ? Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        AppButton(
                          label: '+ Tipe Kamar',
                          icon: Icons.category_outlined,
                          variant: AppButtonVariant.secondary,
                          onPressed: () => _showRoomTypeDialog(context),
                        ),
                        AppButton(
                          label: 'Batch Generator',
                          icon: Icons.auto_awesome_mosaic_outlined,
                          variant: AppButtonVariant.secondary,
                          onPressed: state.roomTypes.isEmpty
                              ? null
                              : () =>
                                    _showBatchDialog(context, state.roomTypes),
                        ),
                        AppButton(
                          label: '+ Tambah Kamar',
                          icon: Icons.add_home_work_outlined,
                          onPressed: () {
                            if (Router.maybeOf(context) != null) {
                              context.router.navigate(RoomFormRoute());
                            }
                          },
                        ),
                      ],
                    )
                  : null,
              headerFilters: showMissingBuilding
                  ? null
                  : _buildFiltersHeader(
                      context,
                      state,
                      isCatalog: isCatalog,
                      canWrite: canWrite,
                    ),
              body: showMissingBuilding
                  ? const AppEmptyState(
                      message:
                          'Buat atau pilih gedung terlebih dahulu untuk mengelola kamar.',
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (state.errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: p.pillRoseBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                state.errorMessage!,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: p.pillRoseFg,
                                ),
                              ),
                            ),
                          ),
                        if (isCatalog && state.selectedCatalogBuilding != null)
                          _CatalogBuildingBanner(
                            building: state.selectedCatalogBuilding!,
                          ),
                        if (state.isLoading && state.rooms.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 48),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (!isCatalog && canWrite && _tabIndex == 1)
                          _buildRoomTypesTab(
                            context,
                            state.roomTypes,
                            canDelete: canDelete,
                          )
                        else
                          _buildRoomsGrid(
                            context,
                            state.filteredRooms,
                            isCatalog: isCatalog,
                            canWrite: canWrite,
                            canDelete: canDelete,
                          ),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFiltersHeader(
    BuildContext context,
    RoomState state, {
    required bool isCatalog,
    required bool canWrite,
  }) {
    final p = context.kost;
    final roomTypeOptions = <String>[
      if (state.roomTypes.isNotEmpty)
        ...state.roomTypes.map((e) => e.name)
      else ...{
        for (final r in state.rooms) r.roomTypeName,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isCatalog && canWrite)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FilterPill(
                  label: 'Daftar Kamar (${state.rooms.length})',
                  selected: _tabIndex == 0,
                  onTap: () => setState(() => _tabIndex = 0),
                ),
                _FilterPill(
                  label: 'Tipe Kamar (${state.roomTypes.length})',
                  selected: _tabIndex == 1,
                  onTap: () => setState(() => _tabIndex = 1),
                ),
              ],
            ),
          ),
        if (_tabIndex == 0 || isCatalog)
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (isCatalog && state.catalogBuildings.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: p.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: state.selectedCatalogBuilding?.id,
                      hint: const Text('Pilih Gedung'),
                      isDense: true,
                      dropdownColor: p.surface,
                      items: [
                        for (final b in state.catalogBuildings)
                          DropdownMenuItem(
                            value: b.id,
                            child: Text('${b.code} — ${b.name}'),
                          ),
                      ],
                      onChanged: (id) {
                        if (id == null) return;
                        final chosen = state.catalogBuildings.firstWhere(
                          (b) => b.id == id,
                        );
                        _cubit.selectCatalogBuilding(chosen);
                      },
                    ),
                  ),
                ),
              if (!isCatalog) ...[
                _FilterPill(
                  label: 'Semua Status',
                  selected: state.statusFilter == null,
                  onTap: () => _cubit.applyStatusFilter(null),
                ),
                _FilterPill(
                  label: 'Tersedia',
                  selected: state.statusFilter == 'available',
                  onTap: () => _cubit.applyStatusFilter('available'),
                ),
                _FilterPill(
                  label: 'Perawatan',
                  selected: state.statusFilter == 'under_maintenance',
                  onTap: () => _cubit.applyStatusFilter('under_maintenance'),
                ),
              ],
              if (roomTypeOptions.isNotEmpty) ...[
                _FilterPill(
                  label: 'Semua Tipe',
                  selected: state.roomTypeFilter == null,
                  onTap: () => _cubit.applyRoomTypeFilter(null),
                ),
                for (final typeName in roomTypeOptions)
                  _FilterPill(
                    label: typeName,
                    selected: state.roomTypeFilter == typeName,
                    onTap: () => _cubit.applyRoomTypeFilter(typeName),
                  ),
              ],
              SizedBox(
                width: 240,
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: _cubit.applySearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Cari nomor/tipe kamar...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildRoomsGrid(
    BuildContext context,
    List<RoomEntity> rooms, {
    required bool isCatalog,
    required bool canWrite,
    required bool canDelete,
  }) {
    if (rooms.isEmpty) {
      return AppEmptyState(
        message: isCatalog
            ? 'Belum ada unit kamar yang cocok pada gedung ini.'
            : 'Belum ada unit kamar sesuai filter. Tambahkan satuan atau via Batch Generator.',
      );
    }

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        for (final room in rooms)
          SizedBox(
            width: 310,
            child: _RoomCatalogCard(
              room: room,
              canWrite: canWrite,
              canDelete: canDelete,
              onTap: () {
                if (Router.maybeOf(context) != null) {
                  context.router.navigate(
                    RoomDetailRoute(
                      roomId: room.id,
                      buildingId: isCatalog ? room.buildingId : null,
                    ),
                  );
                }
              },
              onEdit: canWrite
                  ? () {
                      if (Router.maybeOf(context) != null) {
                        context.router.navigate(RoomEditRoute(roomId: room.id));
                      }
                    }
                  : null,
              onToggleStatus: canWrite
                  ? () => _cubit.togglePhysicalStatus(room)
                  : null,
              onDelete: canDelete
                  ? () => _confirmDeleteRoom(context, room)
                  : null,
            ),
          ),
      ],
    );
  }

  Widget _buildRoomTypesTab(
    BuildContext context,
    List<RoomTypeEntity> roomTypes, {
    required bool canDelete,
  }) {
    final p = context.kost;
    if (roomTypes.isEmpty) {
      return const AppEmptyState(
        message: 'Belum ada tipe kamar. Klik "+ Tipe Kamar" untuk memulai.',
      );
    }

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        for (final rt in roomTypes)
          SizedBox(
            width: 340,
            child: KostBoardCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          rt.name,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit Tipe Kamar',
                        icon: Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: p.textSecondary,
                        ),
                        onPressed: () =>
                            _showRoomTypeDialog(context, existing: rt),
                      ),
                      if (canDelete)
                        IconButton(
                          tooltip: 'Hapus Tipe Kamar',
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: p.pillRoseFg,
                          ),
                          onPressed: () => _confirmDeleteRoomType(context, rt),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (rt.facilities.isEmpty)
                    Text(
                      'Belum ada fasilitas.',
                      style: TextStyle(fontSize: 12, color: p.textMuted),
                    )
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final fac in rt.facilities)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: p.surfaceSubtle,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: p.border),
                            ),
                            child: Text(
                              fac,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: p.textSecondary,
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

  Future<void> _showRoomTypeDialog(
    BuildContext context, {
    RoomTypeEntity? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final facCtrl = TextEditingController(
      text: existing != null ? existing.facilities.join(', ') : '',
    );

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Tambah Tipe Kamar' : 'Edit Tipe Kamar'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Tipe (misal VIP AC)',
                ),
              ),
              const SizedBox(height: 12),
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
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (ok != true || nameCtrl.text.trim().isEmpty) return;
    final facilities = facCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (existing == null) {
      await _cubit.addRoomType(
        name: nameCtrl.text.trim(),
        facilities: facilities,
      );
    } else {
      await _cubit.editRoomType(
        id: existing.id,
        name: nameCtrl.text.trim(),
        facilities: facilities,
      );
    }
  }

  Future<void> _showBatchDialog(
    BuildContext context,
    List<RoomTypeEntity> roomTypes,
  ) async {
    String selectedTypeId = roomTypes.first.id;
    final prefixCtrl = TextEditingController(text: 'A-');
    final startCtrl = TextEditingController(text: '101');
    final countCtrl = TextEditingController(text: '5');
    final floorCtrl = TextEditingController(text: '1');
    final capCtrl = TextEditingController(text: '1');
    final priceCtrl = TextEditingController(text: '1500000');
    final descCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batch Generator Kamar'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedTypeId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Tipe Kamar'),
                  items: [
                    for (final t in roomTypes)
                      DropdownMenuItem(value: t.id, child: Text(t.name)),
                  ],
                  onChanged: (v) {
                    if (v != null) selectedTypeId = v;
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: prefixCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Prefix (A-)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: startCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Mulai No',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: countCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Jumlah'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: floorCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Lantai'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: capCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Kapasitas',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Harga Dasar / Bulan',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi Standar (opsional)',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Generate Unit'),
          ),
        ],
      ),
    );

    if (ok != true) return;
    await _cubit.batchGenerateRooms(
      roomTypeId: selectedTypeId,
      prefix: prefixCtrl.text.trim(),
      startNumber: int.tryParse(startCtrl.text.trim()) ?? 101,
      count: int.tryParse(countCtrl.text.trim()) ?? 1,
      floor: int.tryParse(floorCtrl.text.trim()) ?? 1,
      capacity: int.tryParse(capCtrl.text.trim()) ?? 1,
      basePrice: priceCtrl.text.trim(),
      description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
    );
  }

  Future<void> _confirmDeleteRoom(BuildContext context, RoomEntity room) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Kamar ${room.roomNumber}?'),
        content: const Text(
          'Data kamar akan dihapus permanen jika belum memiliki riwayat kontrak sewa.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _cubit.removeRoom(room.id);
    }
  }

  Future<void> _confirmDeleteRoomType(
    BuildContext context,
    RoomTypeEntity rt,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Tipe "${rt.name}"?'),
        content: const Text(
          'Tipe kamar hanya dapat dihapus jika tidak lagi dipakai oleh unit kamar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _cubit.removeRoomType(rt.id);
    }
  }
}

class _RoomCatalogCard extends StatelessWidget {
  const _RoomCatalogCard({
    required this.room,
    required this.canWrite,
    required this.canDelete,
    required this.onTap,
    this.onEdit,
    this.onToggleStatus,
    this.onDelete,
  });

  final RoomEntity room;
  final bool canWrite;
  final bool canDelete;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onToggleStatus;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final cover = room.primaryImage;

    return KostBoardCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 148,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (cover != null)
                  Image.network(
                    resolveBackendAssetUrl(cover.imageUrl),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: p.surfaceSubtle,
                      child: Icon(
                        Icons.bed_outlined,
                        size: 36,
                        color: p.textMuted,
                      ),
                    ),
                  )
                else
                  Container(
                    color: p.surfaceSubtle,
                    child: Center(
                      child: Icon(
                        Icons.bed_outlined,
                        size: 36,
                        color: p.textMuted,
                      ),
                    ),
                  ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: AppStatusBadge(status: room.physicalStatus),
                ),
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: p.navActiveBg.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      room.roomTypeName,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: p.navActiveFg,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Kamar ${room.roomNumber}',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      'Lt. ${room.floor} · ${room.capacity} org',
                      style: TextStyle(fontSize: 11.5, color: p.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (room.facilities.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final fac in room.facilities.take(3))
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: p.surfaceSubtle,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: p.border),
                          ),
                          child: Text(
                            fac,
                            style: TextStyle(
                              fontSize: 10.5,
                              color: p.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 12),
                Divider(color: p.border),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Text(
                      'Rp ${room.basePrice}/bln',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: p.textPrimary,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (canWrite && onToggleStatus != null)
                          IconButton(
                            tooltip: room.physicalStatus == 'available'
                                ? 'Set Perawatan'
                                : 'Set Tersedia',
                            icon: Icon(
                              Icons.build_circle_outlined,
                              size: 18,
                              color: p.textSecondary,
                            ),
                            onPressed: onToggleStatus,
                          ),
                        if (canWrite && onEdit != null)
                          IconButton(
                            tooltip: 'Edit Kamar',
                            icon: Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: p.textSecondary,
                            ),
                            onPressed: onEdit,
                          ),
                        if (canDelete && onDelete != null)
                          IconButton(
                            tooltip: 'Hapus Kamar',
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: p.pillRoseFg,
                            ),
                            onPressed: onDelete,
                          ),
                        if (!canWrite)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: p.pillAmberBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Lihat & Sewa',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: p.pillAmberFg,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CatalogBuildingBanner extends StatelessWidget {
  const _CatalogBuildingBanner({required this.building});

  final BuildingCatalogItem building;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final policy = building.policy;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.border),
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.apartment_rounded, size: 18, color: p.amber),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    '${building.code} — ${building.name} · ${building.address}',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: p.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            if (policy != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: p.pillAmberBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Min. sewa ${policy.minRentalMonths} bln · ${policy.bookingPolicy == 'auto_approve' ? 'Auto Approve' : 'Approval Staf'}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: p.pillAmberFg,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? p.navActiveBg : p.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? p.navActiveBg : p.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? p.navActiveFg : p.textSecondary,
          ),
        ),
      ),
    );
  }
}
