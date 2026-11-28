import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../building/domain/entities/building.dart';
import '../../../room/domain/entities/room.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/app_empty_state.dart';
import '../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../../../shared/presentation/widgets/app_status_badge.dart';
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
    return BlocProvider.value(
      value: _cubit,
      child: AppShellScaffold(
        title: 'Katalog Kamar & Pengajuan Sewa',
        activeRouteName: CatalogBookingRoute.name,
        body: BlocBuilder<CatalogBookingCubit, CatalogBookingState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(
                      state.errorMessage!,
                      style: const TextStyle(color: AppColors.danger),
                    ),
                  ),
                if (state.successMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(
                      state.successMessage!,
                      style: const TextStyle(color: AppColors.success),
                    ),
                  ),
                if (state.buildings.isNotEmpty)
                  _BuildingCatalogPicker(
                    buildings: state.buildings,
                    selected: state.selectedBuilding,
                    onChanged: _cubit.selectBuilding,
                  ),
                const SizedBox(height: AppSpacing.md),
                if (state.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (state.rooms.isEmpty)
                  const AppEmptyState(
                    message: 'Tidak ada kamar tersedia pada gedung ini.',
                  )
                else
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: [
                      for (final room in state.rooms)
                        _CatalogRoomCard(
                          room: room,
                          onBook: () => _showBookDialog(
                            context,
                            state.selectedBuilding!,
                            room,
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Pengajuan & Kontrak Saya',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final occ in state.myOccupancies)
                  Card(
                    child: ListTile(
                      title: Text('${occ.startDate} → ${occ.endDate}'),
                      subtitle: Text('Rp ${occ.agreedPrice}/bln'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppStatusBadge(status: occ.status),
                          if (occ.status == 'pending_approval' ||
                              occ.status == 'pending_payment' ||
                              occ.status == 'reserved') ...[
                            const SizedBox(width: AppSpacing.sm),
                            AppButton(
                              label: 'Batalkan',
                              variant: AppButtonVariant.ghost,
                              onPressed: () => _cubit.cancelMyOccupancy(occ.id),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _showBookDialog(
    BuildContext context,
    BuildingCatalogItem building,
    RoomEntity room,
  ) async {
    final now = DateTime.now();
    final defaultDate =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final dateCtrl = TextEditingController(text: defaultDate);
    final monthsCtrl = TextEditingController(
      text: '${building.policy?.minRentalMonths ?? 1}',
    );

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Ajukan Sewa Kamar ${room.roomNumber}'),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                decoration: const InputDecoration(labelText: 'Durasi (Bulan)'),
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
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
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
    final policy = selected?.policy;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            SizedBox(
              width: 320,
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: selected?.id ?? buildings.first.id,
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
              Text(
                'Min sewa: ${policy.minRentalMonths} bln · Mode: ${policy.bookingFeeMode} · Finance: ${policy.isFinanceActive ? "Aktif" : "Nonaktif"}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
          ],
        ),
      ),
    );
  }
}

class _CatalogRoomCard extends StatelessWidget {
  const _CatalogRoomCard({required this.room, required this.onBook});

  final RoomEntity room;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kamar ${room.roomNumber}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text('${room.roomTypeName} · Lt ${room.floor}'),
              Text('Kapasitas: ${room.capacity} orang'),
              Text('Tarif: Rp ${room.basePrice}/bln'),
              const SizedBox(height: AppSpacing.md),
              AppButton(label: 'Ajukan Sewa', onPressed: onBook),
            ],
          ),
        ),
      ),
    );
  }
}
