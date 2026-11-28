import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/dio_error_parser.dart';
import '../../../auth/domain/entities/rbac_entities.dart';
import '../../../auth/domain/usecases/get_rbac_overview_usecase.dart';
import '../../../building/domain/entities/building.dart';
import '../../../building/domain/usecases/get_building_catalog_usecase.dart';
import '../../../lease/domain/usecases/create_occupancy_usecase.dart';
import '../../domain/entities/room.dart';
import '../../domain/usecases/room_management_usecases.dart';
import '../../domain/usecases/update_room_status_usecase.dart';

class RoomDetailState extends Equatable {
  const RoomDetailState({
    this.room,
    this.buildingPolicy,
    this.users = const [],
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
  });

  final RoomEntity? room;
  final BuildingCatalogItem? buildingPolicy;
  final List<ManagedUser> users;
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final String? successMessage;

  RoomDetailState copyWith({
    RoomEntity? room,
    BuildingCatalogItem? buildingPolicy,
    List<ManagedUser>? users,
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    String? successMessage,
  }) {
    return RoomDetailState(
      room: room ?? this.room,
      buildingPolicy: buildingPolicy ?? this.buildingPolicy,
      users: users ?? this.users,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
    room,
    buildingPolicy,
    users,
    isLoading,
    isSubmitting,
    errorMessage,
    successMessage,
  ];
}

class RoomDetailCubit extends Cubit<RoomDetailState> {
  RoomDetailCubit({
    required GetRoomDetailUseCase getRoomDetail,
    required UpdateRoomStatusUseCase updateRoomStatus,
    required UploadRoomImageUseCase uploadRoomImage,
    required DeleteRoomImageUseCase deleteRoomImage,
    required DeleteRoomUseCase deleteRoom,
    required CreateOccupancyUseCase createOccupancy,
    required GetBuildingCatalogUseCase getBuildingCatalog,
    required GetRbacOverviewUseCase getRbacOverview,
  }) : _getRoomDetail = getRoomDetail,
       _updateRoomStatus = updateRoomStatus,
       _uploadRoomImage = uploadRoomImage,
       _deleteRoomImage = deleteRoomImage,
       _deleteRoom = deleteRoom,
       _createOccupancy = createOccupancy,
       _getBuildingCatalog = getBuildingCatalog,
       _getRbacOverview = getRbacOverview,
       super(const RoomDetailState());

  final GetRoomDetailUseCase _getRoomDetail;
  final UpdateRoomStatusUseCase _updateRoomStatus;
  final UploadRoomImageUseCase _uploadRoomImage;
  final DeleteRoomImageUseCase _deleteRoomImage;
  final DeleteRoomUseCase _deleteRoom;
  final CreateOccupancyUseCase _createOccupancy;
  final GetBuildingCatalogUseCase _getBuildingCatalog;
  final GetRbacOverviewUseCase _getRbacOverview;

  Future<void> load({
    required String roomId,
    String? catalogBuildingId,
    bool canReadStaff = false,
    bool canAssignOccupancy = false,
  }) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final room = await _getRoomDetail(
        roomId,
        catalogBuildingId: canReadStaff ? null : catalogBuildingId,
      );
      BuildingCatalogItem? buildingItem;
      try {
        final catalog = await _getBuildingCatalog();
        buildingItem = catalog.firstWhere(
          (b) => b.id == (catalogBuildingId ?? room.buildingId),
          orElse: () => catalog.first,
        );
      } catch (_) {}

      var users = const <ManagedUser>[];
      if (canAssignOccupancy) {
        try {
          final overview = await _getRbacOverview(includeUsers: true);
          users = overview.users;
        } catch (_) {}
      }

      emit(
        RoomDetailState(
          room: room,
          buildingPolicy: buildingItem,
          users: users,
          isLoading: false,
        ),
      );
    } catch (err) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
    }
  }

  Future<void> togglePhysicalStatus({String? catalogBuildingId}) async {
    final room = state.room;
    if (room == null) return;
    final next = room.physicalStatus == 'available'
        ? 'under_maintenance'
        : 'available';
    emit(state.copyWith(isSubmitting: true, errorMessage: null));
    try {
      await _updateRoomStatus(room.id, next);
      await load(
        roomId: room.id,
        catalogBuildingId: catalogBuildingId,
        canReadStaff: true,
        canAssignOccupancy: state.users.isNotEmpty,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          successMessage: 'Status fisik kamar diperbarui',
        ),
      );
    } catch (err) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
    }
  }

  Future<bool> uploadImage({
    required Uint8List bytes,
    required String filename,
    bool isPrimary = false,
  }) async {
    final room = state.room;
    if (room == null) return false;
    emit(state.copyWith(isSubmitting: true, errorMessage: null));
    try {
      await _uploadRoomImage(
        roomId: room.id,
        bytes: bytes,
        filename: filename,
        isPrimary: isPrimary,
      );
      await load(
        roomId: room.id,
        canReadStaff: true,
        canAssignOccupancy: state.users.isNotEmpty,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          successMessage: 'Foto kamar berhasil diunggah',
        ),
      );
      return true;
    } catch (err) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
      return false;
    }
  }

  Future<bool> removeImage(String imageId) async {
    final room = state.room;
    if (room == null) return false;
    emit(state.copyWith(isSubmitting: true, errorMessage: null));
    try {
      await _deleteRoomImage(room.id, imageId);
      await load(
        roomId: room.id,
        canReadStaff: true,
        canAssignOccupancy: state.users.isNotEmpty,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          successMessage: 'Foto kamar dihapus',
        ),
      );
      return true;
    } catch (err) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
      return false;
    }
  }

  Future<bool> removeRoom() async {
    final room = state.room;
    if (room == null) return false;
    emit(state.copyWith(isSubmitting: true, errorMessage: null));
    try {
      await _deleteRoom(room.id);
      return true;
    } catch (err) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
      return false;
    }
  }

  Future<bool> submitOccupancy({
    required String startDate,
    required int durationMonths,
    String? primaryUserId,
  }) async {
    final room = state.room;
    if (room == null) return false;
    emit(state.copyWith(isSubmitting: true, errorMessage: null));
    try {
      await _createOccupancy(
        buildingId: room.buildingId,
        roomId: room.id,
        startDate: startDate,
        durationMonths: durationMonths,
        primaryUserId: primaryUserId,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          successMessage: primaryUserId != null
              ? 'Penghuni berhasil dialokasikan ke kamar ${room.roomNumber}'
              : 'Pengajuan sewa kamar ${room.roomNumber} berhasil dikirim',
        ),
      );
      return true;
    } catch (err) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
      return false;
    }
  }
}
