import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/kost_palette.dart';
import '../../../../core/utils/asset_url.dart';
import '../../../../core/utils/pick_image_file.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/app_empty_state.dart';
import '../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../../../shared/presentation/widgets/app_status_badge.dart';
import '../../../shared/presentation/widgets/kost_board_card.dart';
import '../../domain/entities/room.dart';
import '../cubit/room_detail_cubit.dart';

@RoutePage()
class RoomDetailPage extends StatefulWidget {
  const RoomDetailPage({
    super.key,
    @PathParam('id') required this.roomId,
    @QueryParam('buildingId') this.buildingId,
  });

  final String roomId;
  final String? buildingId;

  @override
  State<RoomDetailPage> createState() => _RoomDetailPageState();
}

class _RoomDetailPageState extends State<RoomDetailPage> {
  late final RoomDetailCubit _cubit;
  int _selectedImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _cubit = sl<RoomDetailCubit>();
    _loadInitial();
  }

  void _loadInitial() {
    final user = context.read<AuthBloc>().state.user;
    final canReadStaff =
        user != null && (user.isOwner || user.hasPermission('room:read'));
    final canAssign =
        user != null &&
        (user.isOwner || user.hasPermission('occupancy:assign'));
    _cubit.load(
      roomId: widget.roomId,
      catalogBuildingId: widget.buildingId,
      canReadStaff: canReadStaff,
      canAssignOccupancy: canAssign,
    );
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
    final canWrite =
        user != null && (user.isOwner || user.hasPermission('room:write'));
    final canDelete =
        user != null && (user.isOwner || user.hasPermission('room:delete'));
    final canAssign =
        user != null &&
        (user.isOwner || user.hasPermission('occupancy:assign'));
    final canReadStaff =
        user != null && (user.isOwner || user.hasPermission('room:read'));
    final isWide = MediaQuery.sizeOf(context).width >= 980;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<RoomDetailCubit, RoomDetailState>(
        listener: (context, state) {
          if (state.successMessage != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.successMessage!)));
          }
          if (state.room != null &&
              _selectedImageIndex >= state.room!.images.length) {
            setState(() => _selectedImageIndex = 0);
          }
        },
        builder: (context, state) {
          final room = state.room;

          return AppShellScaffold(
            title: room == null
                ? 'Detail Kamar'
                : 'Kamar ${room.roomNumber} · ${room.roomTypeName}',
            activeRouteName: RoomsRoute.name,
            onBack: () {
              if (Router.maybeOf(context) != null) {
                context.router.navigate(const RoomsRoute());
              }
            },
            headerActions: room != null && (canWrite || canDelete)
                ? Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (canWrite)
                        AppButton(
                          label: 'Edit Kamar',
                          icon: Icons.edit_outlined,
                          variant: AppButtonVariant.secondary,
                          onPressed: () {
                            if (Router.maybeOf(context) != null) {
                              context.router.navigate(
                                RoomEditRoute(roomId: room.id),
                              );
                            }
                          },
                        ),
                      if (canDelete)
                        AppButton(
                          label: 'Hapus',
                          icon: Icons.delete_outline_rounded,
                          variant: AppButtonVariant.danger,
                          onPressed: () => _confirmDelete(context, room),
                        ),
                    ],
                  )
                : null,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: p.pillRoseBg,
                        borderRadius: BorderRadius.circular(14),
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
                if (state.isLoading && room == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 64),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (room == null)
                  AppEmptyState(
                    message: 'Data kamar tidak ditemukan atau akses ditolak.',
                    onRetry: _loadInitial,
                  )
                else if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 7,
                        child: _buildMainInfoColumn(
                          context,
                          room,
                          canWrite: canWrite,
                          canDelete: canDelete,
                          isSubmitting: state.isSubmitting,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 5,
                        child: _RoomActionCard(
                          room: room,
                          buildingPolicy: state.buildingPolicy,
                          users: state.users,
                          canWrite: canWrite,
                          canAssign: canAssign,
                          canReadStaff: canReadStaff,
                          isSubmitting: state.isSubmitting,
                          onToggleStatus: () => _cubit.togglePhysicalStatus(
                            catalogBuildingId: widget.buildingId,
                          ),
                          onSubmitOccupancy:
                              ({
                                required String startDate,
                                required int durationMonths,
                                String? primaryUserId,
                              }) => _cubit.submitOccupancy(
                                startDate: startDate,
                                durationMonths: durationMonths,
                                primaryUserId: primaryUserId,
                              ),
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildMainInfoColumn(
                        context,
                        room,
                        canWrite: canWrite,
                        canDelete: canDelete,
                        isSubmitting: state.isSubmitting,
                      ),
                      const SizedBox(height: 16),
                      _RoomActionCard(
                        room: room,
                        buildingPolicy: state.buildingPolicy,
                        users: state.users,
                        canWrite: canWrite,
                        canAssign: canAssign,
                        canReadStaff: canReadStaff,
                        isSubmitting: state.isSubmitting,
                        onToggleStatus: () => _cubit.togglePhysicalStatus(
                          catalogBuildingId: widget.buildingId,
                        ),
                        onSubmitOccupancy:
                            ({
                              required String startDate,
                              required int durationMonths,
                              String? primaryUserId,
                            }) => _cubit.submitOccupancy(
                              startDate: startDate,
                              durationMonths: durationMonths,
                              primaryUserId: primaryUserId,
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

  Widget _buildMainInfoColumn(
    BuildContext context,
    RoomEntity room, {
    required bool canWrite,
    required bool canDelete,
    required bool isSubmitting,
  }) {
    final p = context.kost;
    final images = room.images;
    final activeImage = images.isNotEmpty && _selectedImageIndex < images.length
        ? images[_selectedImageIndex]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KostBoardCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (activeImage != null)
                        Image.network(
                          resolveBackendAssetUrl(activeImage.imageUrl),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: p.surfaceSubtle,
                            child: Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                size: 42,
                                color: p.textMuted,
                              ),
                            ),
                          ),
                        )
                      else
                        Container(
                          color: p.surfaceSubtle,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.photo_library_outlined,
                                  size: 44,
                                  color: p.textMuted,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Belum ada foto kamar',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: p.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: AppStatusBadge(status: room.physicalStatus),
                      ),
                      if (activeImage?.isPrimary == true)
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: p.navActiveBg.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Foto Utama',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: p.navActiveFg,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  if (images.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < images.length; i++)
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () =>
                                    setState(() => _selectedImageIndex = i),
                                child: Container(
                                  width: 68,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: i == _selectedImageIndex
                                          ? p.amber
                                          : p.border,
                                      width: i == _selectedImageIndex ? 2 : 1,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      resolveBackendAssetUrl(
                                        images[i].imageUrl,
                                      ),
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Icon(
                                        Icons.image_not_supported_outlined,
                                        color: p.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (canWrite || canDelete)
                                Positioned(
                                  top: -6,
                                  right: -6,
                                  child: InkWell(
                                    onTap: isSubmitting
                                        ? null
                                        : () =>
                                              _cubit.removeImage(images[i].id),
                                    child: Container(
                                      width: 20,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        color: p.pillRoseFg,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close_rounded,
                                        size: 13,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                  if (canWrite)
                    AppButton(
                      label: 'Unggah Foto',
                      icon: Icons.add_a_photo_outlined,
                      variant: AppButtonVariant.secondary,
                      isLoading: isSubmitting,
                      onPressed: isSubmitting
                          ? null
                          : () => _pickAndUploadPhoto(room),
                    ),
                ],
              ),
              if (canWrite) ...[
                const SizedBox(height: 8),
                Text(
                  'Penyimpanan lokal server (dev) · Format JPG/PNG/WEBP maksimal 5MB.',
                  style: TextStyle(fontSize: 11, color: p.textMuted),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        KostBoardCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Spesifikasi & Fasilitas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _SpecPill(
                    icon: Icons.layers_outlined,
                    label: 'Lantai ${room.floor}',
                  ),
                  _SpecPill(
                    icon: Icons.people_outline_rounded,
                    label: 'Kapasitas ${room.capacity} orang',
                  ),
                  _SpecPill(
                    icon: Icons.category_outlined,
                    label: room.roomTypeName,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Fasilitas Termasuk',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              if (room.facilities.isEmpty)
                Text(
                  'Belum ada daftar fasilitas pada tipe kamar ini.',
                  style: TextStyle(fontSize: 12.5, color: p.textMuted),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final fac in room.facilities)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: p.surfaceSubtle,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: p.border),
                        ),
                        child: Text(
                          fac,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 16),
              Divider(color: p.border),
              const SizedBox(height: 12),
              Text(
                'Deskripsi Kamar',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                (room.description != null &&
                        room.description!.trim().isNotEmpty)
                    ? room.description!
                    : 'Unit kamar nyaman dengan akses lingkungan terintegrasi KostFlow.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: p.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickAndUploadPhoto(RoomEntity room) async {
    final picked = await pickImageFile();
    if (picked == null) return;
    await _cubit.uploadImage(
      bytes: picked.bytes,
      filename: picked.filename,
      isPrimary: room.images.isEmpty,
    );
  }

  Future<void> _confirmDelete(BuildContext context, RoomEntity room) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Kamar ${room.roomNumber}?'),
        content: const Text(
          'Tindakan ini menghapus data kamar beserta galeri fotonya. Kamar tidak dapat dihapus jika memiliki kontrak aktif.',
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
    if (confirmed != true) return;
    final ok = await _cubit.removeRoom();
    if (ok && context.mounted && Router.maybeOf(context) != null) {
      context.router.navigate(const RoomsRoute());
    }
  }
}

class _SpecPill extends StatelessWidget {
  const _SpecPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: p.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: p.amber),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: p.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomActionCard extends StatefulWidget {
  const _RoomActionCard({
    required this.room,
    required this.buildingPolicy,
    required this.users,
    required this.canWrite,
    required this.canAssign,
    required this.canReadStaff,
    required this.isSubmitting,
    required this.onToggleStatus,
    required this.onSubmitOccupancy,
  });

  final RoomEntity room;
  final dynamic buildingPolicy;
  final List<dynamic> users;
  final bool canWrite;
  final bool canAssign;
  final bool canReadStaff;
  final bool isSubmitting;
  final VoidCallback onToggleStatus;
  final Future<bool> Function({
    required String startDate,
    required int durationMonths,
    String? primaryUserId,
  })
  onSubmitOccupancy;

  @override
  State<_RoomActionCard> createState() => _RoomActionCardState();
}

class _RoomActionCardState extends State<_RoomActionCard> {
  late final TextEditingController _startDateCtrl;
  late final TextEditingController _durationCtrl;
  String? _selectedUserId;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final defaultDate =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    _startDateCtrl = TextEditingController(text: defaultDate);
    final minMonths = widget.buildingPolicy?.policy?.minRentalMonths ?? 1;
    _durationCtrl = TextEditingController(text: '$minMonths');
  }

  @override
  void didUpdateWidget(covariant _RoomActionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.buildingPolicy != widget.buildingPolicy &&
        widget.buildingPolicy?.policy != null) {
      final minMonths = widget.buildingPolicy.policy.minRentalMonths as int;
      final current = int.tryParse(_durationCtrl.text) ?? 1;
      if (current < minMonths) {
        _durationCtrl.text = '$minMonths';
      }
    }
  }

  @override
  void dispose() {
    _startDateCtrl.dispose();
    _durationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    final policy = widget.buildingPolicy?.policy;
    final minMonths = (policy?.minRentalMonths as int?) ?? 1;
    final duration = int.tryParse(_durationCtrl.text.trim()) ?? 0;
    final durationInvalid = duration < minMonths;
    final isAvailable = widget.room.physicalStatus == 'available';

    return KostBoardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Harga Sewa Dasar',
            style: TextStyle(fontSize: 12, color: p.textMuted),
          ),
          const SizedBox(height: 4),
          Text(
            'Rp ${widget.room.basePrice} / bln',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: p.textPrimary,
            ),
          ),
          if (policy != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kebijakan Gedung',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Persetujuan: ${kostBookingPolicyLabel(policy.bookingPolicy)} · Min. $minMonths bulan',
                    style: TextStyle(fontSize: 12, color: p.textSecondary),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Divider(color: p.border),
          const SizedBox(height: 16),
          if (widget.canWrite || widget.canAssign) ...[
            Text(
              'Aksi Pengelola',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: p.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            if (widget.canWrite)
              AppButton(
                label: isAvailable ? 'Set Perawatan' : 'Set Tersedia',
                icon: Icons.build_circle_outlined,
                variant: AppButtonVariant.secondary,
                onPressed: widget.isSubmitting ? null : widget.onToggleStatus,
              ),
            if (widget.canAssign) ...[
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _selectedUserId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Pilih Penghuni (Alokasi Manual)',
                ),
                items: [
                  for (final u in widget.users)
                    DropdownMenuItem<String>(
                      value: u.id as String,
                      child: Text('${u.name} (${u.email})'),
                    ),
                ],
                onChanged: (v) => setState(() => _selectedUserId = v),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _startDateCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Mulai (YYYY-MM-DD)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _durationCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Durasi (bulan)',
                      ),
                    ),
                  ),
                ],
              ),
              if (durationInvalid)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Minimal durasi sewa adalah $minMonths bulan.',
                    style: TextStyle(fontSize: 11.5, color: p.pillRoseFg),
                  ),
                ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Alokasikan Penghuni',
                icon: Icons.person_add_alt_1_outlined,
                isLoading: widget.isSubmitting,
                onPressed:
                    (!isAvailable ||
                        _selectedUserId == null ||
                        durationInvalid ||
                        widget.isSubmitting)
                    ? null
                    : () async {
                        final ok = await widget.onSubmitOccupancy(
                          startDate: _startDateCtrl.text.trim(),
                          durationMonths: duration,
                          primaryUserId: _selectedUserId,
                        );
                        if (ok &&
                            context.mounted &&
                            Router.maybeOf(context) != null) {
                          context.router.navigate(const OccupanciesRoute());
                        }
                      },
              ),
            ],
          ] else ...[
            Text(
              'Ajukan Penyewaan Kamar',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: p.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _startDateCtrl,
              decoration: const InputDecoration(
                labelText: 'Tanggal Mulai (YYYY-MM-DD)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _durationCtrl,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Durasi Sewa (min. $minMonths bulan)',
              ),
            ),
            if (durationInvalid)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Durasi minimal gedung ini adalah $minMonths bulan.',
                  style: TextStyle(fontSize: 11.5, color: p.pillRoseFg),
                ),
              ),
            if (!isAvailable)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Kamar sedang dalam status ${widget.room.physicalStatus}.',
                  style: TextStyle(fontSize: 11.5, color: p.pillRoseFg),
                ),
              ),
            const SizedBox(height: 14),
            AppButton(
              label: 'Ajukan Sewa Kamar',
              icon: Icons.check_circle_outline_rounded,
              isLoading: widget.isSubmitting,
              onPressed:
                  (!isAvailable || durationInvalid || widget.isSubmitting)
                  ? null
                  : () async {
                      final ok = await widget.onSubmitOccupancy(
                        startDate: _startDateCtrl.text.trim(),
                        durationMonths: duration,
                      );
                      if (ok &&
                          context.mounted &&
                          Router.maybeOf(context) != null) {
                        context.router.navigate(const OccupanciesRoute());
                      }
                    },
            ),
          ],
        ],
      ),
    );
  }
}
