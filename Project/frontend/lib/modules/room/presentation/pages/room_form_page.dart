import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/network/dio_error_parser.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/kost_palette.dart';
import '../../../../core/utils/asset_url.dart';
import '../../../../core/utils/pick_image_file.dart';
import '../../../shared/presentation/widgets/app_button.dart';
import '../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../../../shared/presentation/widgets/kost_board_card.dart';
import '../../domain/entities/room.dart';
import '../../domain/usecases/create_room_usecase.dart';
import '../../domain/usecases/get_room_types_usecase.dart';
import '../../domain/usecases/room_management_usecases.dart';

@RoutePage()
class RoomEditPage extends StatelessWidget {
  const RoomEditPage({super.key, @PathParam('id') required this.roomId});

  final String roomId;

  @override
  Widget build(BuildContext context) {
    return RoomFormPage(roomId: roomId);
  }
}

@RoutePage()
class RoomFormPage extends StatefulWidget {
  const RoomFormPage({super.key, this.roomId});

  final String? roomId;

  @override
  State<RoomFormPage> createState() => _RoomFormPageState();
}

class _RoomFormPageState extends State<RoomFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _numberCtrl = TextEditingController();
  final _floorCtrl = TextEditingController(text: '1');
  final _capacityCtrl = TextEditingController(text: '1');
  final _priceCtrl = TextEditingController(text: '1500000');
  final _descCtrl = TextEditingController();

  List<RoomTypeEntity> _roomTypes = const [];
  List<RoomImageEntity> _uploadedImages = const [];
  final List<PickedImageFile> _pendingUploads = [];
  String? _selectedTypeId;
  String _physicalStatus = 'available';
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  bool get _isEdit => widget.roomId != null;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final types = await sl<GetRoomTypesUseCase>()();
      RoomEntity? existing;
      if (widget.roomId != null) {
        existing = await sl<GetRoomDetailUseCase>()(widget.roomId!);
      }
      if (!mounted) return;
      setState(() {
        _roomTypes = types;
        if (existing != null) {
          _numberCtrl.text = existing.roomNumber;
          _floorCtrl.text = '${existing.floor}';
          _capacityCtrl.text = '${existing.capacity}';
          _priceCtrl.text = existing.basePrice;
          _descCtrl.text = existing.description ?? '';
          _physicalStatus = existing.physicalStatus;
          _selectedTypeId =
              existing.roomTypeId ?? (types.isNotEmpty ? types.first.id : null);
          _uploadedImages = existing.images;
        } else if (types.isNotEmpty) {
          _selectedTypeId = types.first.id;
        }
        _isLoading = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = extractServerErrorMessage(err);
      });
    }
  }

  @override
  void dispose() {
    _numberCtrl.dispose();
    _floorCtrl.dispose();
    _capacityCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return AppShellScaffold(
      title: _isEdit ? 'Edit Unit Kamar' : 'Tambah Unit Kamar',
      activeRouteName: RoomsRoute.name,
      headerActions: AppButton(
        label: 'Kembali',
        icon: Icons.arrow_back_rounded,
        variant: AppButtonVariant.secondary,
        onPressed: () {
          if (Router.maybeOf(context) != null) {
            context.router.navigate(const RoomsRoute());
          }
        },
      ),
      body: _isLoading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 64),
              child: Center(child: CircularProgressIndicator()),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: KostBoardCard(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: p.pillRoseBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _errorMessage!,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: p.pillRoseFg,
                                ),
                              ),
                            ),
                          ),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedTypeId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Tipe Kamar',
                          ),
                          items: [
                            for (final t in _roomTypes)
                              DropdownMenuItem(
                                value: t.id,
                                child: Text(t.name),
                              ),
                          ],
                          onChanged: (v) => setState(() => _selectedTypeId = v),
                          validator: (v) => v == null || v.isEmpty
                              ? 'Pilih tipe kamar terlebih dahulu'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _numberCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Nomor Kamar (misal A-101)',
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Nomor kamar wajib diisi'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _priceCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Harga Dasar / Bulan (Rp)',
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Harga wajib diisi'
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _floorCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Lantai',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _capacityCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Kapasitas Penghuni',
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_isEdit) ...[
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            initialValue: _physicalStatus,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Status Fisik Unit',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'available',
                                child: Text('Tersedia'),
                              ),
                              DropdownMenuItem(
                                value: 'under_maintenance',
                                child: Text('Perawatan'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _physicalStatus = v);
                              }
                            },
                          ),
                        ],
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _descCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Deskripsi Kamar (opsional)',
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Divider(color: p.border),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Galeri Foto Kamar',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'Upload file lokal server (dev) · Max 5MB (JPG/PNG/WEBP).',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: p.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AppButton(
                              label: 'Pilih Foto',
                              icon: Icons.add_photo_alternate_outlined,
                              variant: AppButtonVariant.secondary,
                              onPressed: _isSaving ? null : _pickPhoto,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (_uploadedImages.isNotEmpty ||
                            _pendingUploads.isNotEmpty)
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (final img in _uploadedImages)
                                _ImageThumbTile(
                                  imageWidget: Image.network(
                                    resolveBackendAssetUrl(img.imageUrl),
                                    fit: BoxFit.cover,
                                  ),
                                  onRemove: () => _deleteUploadedImage(img.id),
                                ),
                              for (var i = 0; i < _pendingUploads.length; i++)
                                _ImageThumbTile(
                                  imageWidget: Image.memory(
                                    _pendingUploads[i].bytes,
                                    fit: BoxFit.cover,
                                  ),
                                  onRemove: () => setState(
                                    () => _pendingUploads.removeAt(i),
                                  ),
                                ),
                            ],
                          ),
                        const SizedBox(height: 24),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            AppButton(
                              label: 'Batal',
                              variant: AppButtonVariant.ghost,
                              onPressed: () {
                                if (Router.maybeOf(context) != null) {
                                  context.router.navigate(const RoomsRoute());
                                }
                              },
                            ),
                            AppButton(
                              label: _isEdit
                                  ? 'Simpan Perubahan'
                                  : 'Simpan Kamar',
                              icon: Icons.save_outlined,
                              isLoading: _isSaving,
                              onPressed: _isSaving ? null : _submit,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Future<void> _pickPhoto() async {
    final picked = await pickImageFile();
    if (picked == null) return;
    if (_isEdit && widget.roomId != null) {
      setState(() => _isSaving = true);
      try {
        final created = await sl<UploadRoomImageUseCase>()(
          roomId: widget.roomId!,
          bytes: picked.bytes,
          filename: picked.filename,
          isPrimary: _uploadedImages.isEmpty,
        );
        if (!mounted) return;
        setState(() {
          _uploadedImages = [..._uploadedImages, created];
          _isSaving = false;
        });
      } catch (err) {
        if (!mounted) return;
        setState(() {
          _isSaving = false;
          _errorMessage = extractServerErrorMessage(err);
        });
      }
    } else {
      setState(() => _pendingUploads.add(picked));
    }
  }

  Future<void> _deleteUploadedImage(String imageId) async {
    if (widget.roomId == null) return;
    setState(() => _isSaving = true);
    try {
      await sl<DeleteRoomImageUseCase>()(widget.roomId!, imageId);
      if (!mounted) return;
      setState(() {
        _uploadedImages = _uploadedImages
            .where((e) => e.id != imageId)
            .toList();
        _isSaving = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = extractServerErrorMessage(err);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedTypeId == null) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      final floor = int.tryParse(_floorCtrl.text.trim()) ?? 1;
      final capacity = int.tryParse(_capacityCtrl.text.trim()) ?? 1;
      final desc = _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim();

      late RoomEntity saved;
      if (_isEdit && widget.roomId != null) {
        saved = await sl<UpdateRoomUseCase>()(
          roomId: widget.roomId!,
          roomTypeId: _selectedTypeId,
          roomNumber: _numberCtrl.text.trim(),
          floor: floor,
          capacity: capacity,
          basePrice: _priceCtrl.text.trim(),
          physicalStatus: _physicalStatus,
          description: desc,
        );
      } else {
        saved = await sl<CreateRoomUseCase>()(
          roomTypeId: _selectedTypeId!,
          roomNumber: _numberCtrl.text.trim(),
          floor: floor,
          capacity: capacity,
          basePrice: _priceCtrl.text.trim(),
          description: desc,
        );
        for (var i = 0; i < _pendingUploads.length; i++) {
          final file = _pendingUploads[i];
          await sl<UploadRoomImageUseCase>()(
            roomId: saved.id,
            bytes: file.bytes,
            filename: file.filename,
            isPrimary: i == 0,
          );
        }
      }
      if (!mounted) return;
      if (Router.maybeOf(context) != null) {
        context.router.navigate(RoomDetailRoute(roomId: saved.id));
      }
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = extractServerErrorMessage(err);
      });
    }
  }
}

class _ImageThumbTile extends StatelessWidget {
  const _ImageThumbTile({required this.imageWidget, required this.onRemove});

  final Widget imageWidget;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = context.kost;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 96,
          height: 72,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: imageWidget,
          ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: InkWell(
            onTap: onRemove,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: p.pillRoseFg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close_rounded,
                size: 14,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
