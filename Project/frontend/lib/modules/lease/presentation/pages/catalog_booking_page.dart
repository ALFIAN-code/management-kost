import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/kost_palette.dart';
import '../../../building/domain/entities/building.dart';
import '../../../room/domain/entities/room.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/app_empty_state.dart';
import '../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../../../shared/presentation/widgets/app_status_badge.dart';
import '../../../shared/presentation/widgets/kost_board_card.dart';
import '../cubit/catalog_booking_cubit.dart';

@RoutePage()
class CatalogBookingPage extends StatefulWidget {
  const CatalogBookingPage({super.key});

  @override
  State<CatalogBookingPage> createState() => _CatalogBookingPageState();
}

class _CatalogBookingPageState extends State<CatalogBookingPage> {
  late final CatalogBookingCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<CatalogBookingCubit>()..loadInitial();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<CatalogBookingCubit, CatalogBookingState>(
        listener: (context, state) {
          if (state.successMessage != null) {
            KostToast.show(
              context,
              title: 'Berhasil',
              subtitle: state.successMessage,
              tone: KostToastTone.green,
            );
          }
        },
        builder: (context, state) {
          return AppShellScaffold(
            title: 'Katalog Kamar & Pengajuan Sewa',
            activeRouteName: CatalogBookingRoute.name,
            headerFilters: state.buildings.isNotEmpty
                ? SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final b in state.buildings) ...[
                          KostFilterPill(
                            label: '${b.code} — ${b.name}',
                            count: b.totalRooms,
                            selected: state.selectedBuilding?.id == b.id,
                            onTap: () => _cubit.selectBuilding(b),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  )
                : null,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: p.pillRoseBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        state.errorMessage!,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: p.pillRoseFg,
                        ),
                      ),
                    ),
                  ),
                if (state.successMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: p.pillGreenBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        state.successMessage!,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: p.pillGreenFg,
                        ),
                      ),
                    ),
                  ),
                if (state.buildings.isNotEmpty)
                  _BuildingCatalogPicker(
                    buildings: state.buildings,
                    selected: state.selectedBuilding,
                    onChanged: _cubit.selectBuilding,
                  ),
                const SizedBox(height: 18),
                if (state.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (state.rooms.isEmpty)
                  const AppEmptyState(
                    message: 'Tidak ada kamar tersedia pada gedung ini.',
                  )
                else
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      for (final room in state.rooms)
                        _CatalogRoomCard(
                          room: room,
                          building: state.selectedBuilding,
                          onBook: () => _showBookDialog(
                            context,
                            state.selectedBuilding!,
                            room,
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 28),
                Text(
                  'Pengajuan & Kontrak Saya',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                if (state.myOccupancies.isEmpty)
                  const AppEmptyState(
                    message: 'Anda belum memiliki pengajuan atau kontrak sewa.',
                  )
                else
                  Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      for (final occ in state.myOccupancies)
                        SizedBox(
                          width: 480,
                          child: KostBoardCard(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${occ.startDate} → ${occ.endDate}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: p.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Rp ${occ.agreedPrice}/bln',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                          color: p.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppStatusBadge(status: occ.status),
                                    if (occ.status == 'pending_approval' ||
                                        occ.status == 'pending_payment' ||
                                        occ.status == 'reserved') ...[
                                      const SizedBox(width: 8),
                                      AppButton(
                                        label: 'Batalkan',
                                        variant: AppButtonVariant.ghost,
                                        onPressed: () =>
                                            _cubit.cancelMyOccupancy(occ.id),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showBookDialog(
    BuildContext context,
    BuildingCatalogItem building,
    RoomEntity room,
  ) async {
    final p = context.kost;
    final now = DateTime.now();
    final defaultDate =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final minMonths = building.policy?.minRentalMonths ?? 1;
    final dateCtrl = TextEditingController(text: defaultDate);
    final monthsCtrl = TextEditingController(text: '$minMonths');
    int enteredMonths = minMonths;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isUnderMin = enteredMonths < minMonths;
          return AlertDialog(
            title: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${building.name} · Min. sewa $minMonths bulan',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: p.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Ajukan Sewa Kamar ${room.roomNumber}',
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
                  onPressed: () => Navigator.of(ctx).pop(false),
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
                  TextField(
                    controller: dateCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Mulai (YYYY-MM-DD)',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: monthsCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (v) {
                      setModalState(() {
                        enteredMonths = int.tryParse(v) ?? 0;
                      });
                    },
                    decoration: const InputDecoration(
                      labelText: 'Durasi (Bulan)',
                    ),
                  ),
                  if (isUnderMin) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: p.pillRoseBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Minimal durasi sewa di ${building.name} adalah $minMonths bulan.',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: p.pillRoseFg,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.surfaceSubtle,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.border),
                    ),
                    child: Text(
                      'Menggunakan penguncian transaksi PostgreSQL agar bebas pemesanan ganda.',
                      style: TextStyle(fontSize: 11.5, color: p.textSecondary),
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
                label: 'Ajukan Sewa',
                onPressed: isUnderMin
                    ? null
                    : () => Navigator.of(ctx).pop(true),
              ),
            ],
          );
        },
      ),
    );
    if (ok == true) {
      await _cubit.bookRoom(
        buildingId: building.id,
        roomId: room.id,
        startDate: dateCtrl.text.trim(),
        durationMonths: int.tryParse(monthsCtrl.text) ?? 1,
      );
    }
  }
}

class _BuildingCatalogPicker extends StatelessWidget {
  const _BuildingCatalogPicker({
    required this.buildings,
    required this.selected,
    required this.onChanged,
  });

  final List<BuildingCatalogItem> buildings;
  final BuildingCatalogItem? selected;
  final ValueChanged<BuildingCatalogItem> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final policy = selected?.policy;
    return KostBoardCard(
      padding: const EdgeInsets.all(18),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [
          SizedBox(
            width: 320,
            child: DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: selected?.id ?? buildings.first.id,
              dropdownColor: p.surface,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: p.textPrimary,
              ),
              decoration: const InputDecoration(labelText: 'Pilih Gedung'),
              items: [
                for (final b in buildings)
                  DropdownMenuItem(
                    value: b.id,
                    child: Text(
                      '${b.code} — ${b.name}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (id) {
                if (id == null) return;
                onChanged(buildings.firstWhere((b) => b.id == id));
              },
            ),
          ),
          if (policy != null)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _PolicyChip(
                  label: 'Min sewa: ${policy.minRentalMonths} bln',
                  bg: p.pillAmberBg,
                  fg: p.pillAmberFg,
                ),
                _PolicyChip(
                  label: 'Mode: ${policy.bookingFeeMode}',
                  bg: p.pillBlueBg,
                  fg: p.pillBlueFg,
                ),
                _PolicyChip(
                  label:
                      'Finance: ${policy.isFinanceActive ? "Aktif" : "Nonaktif"}',
                  bg: policy.isFinanceActive ? p.pillGreenBg : p.surfaceSubtle,
                  fg: policy.isFinanceActive ? p.pillGreenFg : p.textSecondary,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _PolicyChip extends StatelessWidget {
  const _PolicyChip({required this.label, required this.bg, required this.fg});

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

class _CatalogRoomCard extends StatelessWidget {
  const _CatalogRoomCard({
    required this.room,
    required this.building,
    required this.onBook,
  });

  final RoomEntity room;
  final BuildingCatalogItem? building;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return SizedBox(
      width: 300,
      child: KostBoardCard(
        onTap: onBook,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (building != null)
                        Text(
                          building!.name,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: p.amber,
                          ),
                        ),
                      Text(
                        'Kamar ${room.roomNumber}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const AppStatusBadge(status: 'available'),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${room.roomTypeName} · Lt ${room.floor} · ${room.capacity} orang',
              style: TextStyle(fontSize: 12, color: p.textSecondary),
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
                        'Tarif Bulanan',
                        style: TextStyle(fontSize: 11, color: p.textMuted),
                      ),
                      Text(
                        'Rp ${room.basePrice}/bln',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: p.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  AppButton(label: 'Ajukan Sewa', onPressed: onBook),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
