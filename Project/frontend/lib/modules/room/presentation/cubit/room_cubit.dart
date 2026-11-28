import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/dio_error_parser.dart';
import '../../../building/domain/entities/building.dart';
import '../../../building/domain/usecases/get_building_catalog_usecase.dart';
import '../../domain/entities/room.dart';
import '../../domain/usecases/create_room_type_usecase.dart';
import '../../domain/usecases/create_room_usecase.dart';
import '../../domain/usecases/get_room_catalog_usecase.dart';
import '../../domain/usecases/get_room_types_usecase.dart';
import '../../domain/usecases/get_rooms_usecase.dart';
import '../../domain/usecases/room_management_usecases.dart';
import '../../domain/usecases/update_room_status_usecase.dart';

class RoomState extends Equatable {
  const RoomState({
    this.roomTypes = const [],
    this.rooms = const [],
    this.catalogBuildings = const [],
    this.selectedCatalogBuilding,
    this.statusFilter,
    this.roomTypeFilter,
    this.searchQuery = '',
    this.isCatalogMode = false,
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
  });

  final List<RoomTypeEntity> roomTypes;
  final List<RoomEntity> rooms;
  final List<BuildingCatalogItem> catalogBuildings;
  final BuildingCatalogItem? selectedCatalogBuilding;
  final String? statusFilter;
  final String? roomTypeFilter;
  final String searchQuery;
  final bool isCatalogMode;
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;

  List<RoomEntity> get filteredRooms {
    final q = searchQuery.trim().toLowerCase();
    return rooms.where((room) {
      if (roomTypeFilter != null &&
          roomTypeFilter!.isNotEmpty &&
          room.roomTypeId != roomTypeFilter &&
          room.roomTypeName != roomTypeFilter) {
        return false;
      }
      if (statusFilter != null &&
          statusFilter!.isNotEmpty &&
          room.physicalStatus != statusFilter) {
        return false;
      }
      if (q.isNotEmpty) {
        final matchNum = room.roomNumber.toLowerCase().contains(q);
        final matchType = room.roomTypeName.toLowerCase().contains(q);
        if (!matchNum && !matchType) return false;
      }
      return true;
    }).toList();
  }

  RoomState copyWith({
    List<RoomTypeEntity>? roomTypes,
    List<RoomEntity>? rooms,
    List<BuildingCatalogItem>? catalogBuildings,
    BuildingCatalogItem? selectedCatalogBuilding,
    String? statusFilter,
    bool clearStatusFilter = false,
    String? roomTypeFilter,
    bool clearRoomTypeFilter = false,
    String? searchQuery,
    bool? isCatalogMode,
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
  }) {
    return RoomState(
      roomTypes: roomTypes ?? this.roomTypes,
      rooms: rooms ?? this.rooms,
      catalogBuildings: catalogBuildings ?? this.catalogBuildings,
      selectedCatalogBuilding:
          selectedCatalogBuilding ?? this.selectedCatalogBuilding,
      statusFilter: clearStatusFilter
          ? null
          : (statusFilter ?? this.statusFilter),
      roomTypeFilter: clearRoomTypeFilter
          ? null
          : (roomTypeFilter ?? this.roomTypeFilter),
      searchQuery: searchQuery ?? this.searchQuery,
      isCatalogMode: isCatalogMode ?? this.isCatalogMode,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
    roomTypes,
    rooms,
    catalogBuildings,
    selectedCatalogBuilding,
    statusFilter,
    roomTypeFilter,
    searchQuery,
    isCatalogMode,
    isLoading,
    errorMessage,
    successMessage,
  ];
}

class RoomCubit extends Cubit<RoomState> {
  RoomCubit({
    required GetRoomTypesUseCase getRoomTypes,
    required CreateRoomTypeUseCase createRoomType,
    required GetRoomsUseCase getRooms,
    required CreateRoomUseCase createRoom,
    required UpdateRoomStatusUseCase updateRoomStatus,
    UpdateRoomTypeUseCase? updateRoomType,
    DeleteRoomTypeUseCase? deleteRoomType,
    BatchCreateRoomsUseCase? batchCreateRooms,
    DeleteRoomUseCase? deleteRoom,
    GetBuildingCatalogUseCase? getBuildingCatalog,
    GetRoomCatalogUseCase? getRoomCatalog,
  }) : _getRoomTypes = getRoomTypes,
       _createRoomType = createRoomType,
       _getRooms = getRooms,
       _createRoom = createRoom,
       _updateRoomStatus = updateRoomStatus,
       _updateRoomType = updateRoomType,
       _deleteRoomType = deleteRoomType,
       _batchCreateRooms = batchCreateRooms,
       _deleteRoom = deleteRoom,
       _getBuildingCatalog = getBuildingCatalog,
       _getRoomCatalog = getRoomCatalog,
       super(const RoomState());

  final GetRoomTypesUseCase _getRoomTypes;
  final CreateRoomTypeUseCase _createRoomType;
  final GetRoomsUseCase _getRooms;
  final CreateRoomUseCase _createRoom;
  final UpdateRoomStatusUseCase _updateRoomStatus;
  final UpdateRoomTypeUseCase? _updateRoomType;
  final DeleteRoomTypeUseCase? _deleteRoomType;
  final BatchCreateRoomsUseCase? _batchCreateRooms;
  final DeleteRoomUseCase? _deleteRoom;
  final GetBuildingCatalogUseCase? _getBuildingCatalog;
  final GetRoomCatalogUseCase? _getRoomCatalog;

  Future<void> loadAll({String? physicalStatus}) async {
    final filter = physicalStatus ?? state.statusFilter;
    emit(
      state.copyWith(isLoading: true, isCatalogMode: false, errorMessage: null),
    );
    try {
      final results = await Future.wait([
        _getRoomTypes(),
        _getRooms(physicalStatus: filter),
      ]);
      emit(
        state.copyWith(
          roomTypes: results[0] as List<RoomTypeEntity>,
          rooms: results[1] as List<RoomEntity>,
          statusFilter: filter,
          clearStatusFilter: filter == null,
          isCatalogMode: false,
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

  Future<void> loadCatalog({String? buildingId}) async {
    final getBuildings = _getBuildingCatalog;
    final getCatalogRooms = _getRoomCatalog;
    if (getBuildings == null || getCatalogRooms == null) return;

    emit(
      state.copyWith(isLoading: true, isCatalogMode: true, errorMessage: null),
    );
    try {
      final buildings = await getBuildings();
      BuildingCatalogItem? chosen;
      if (buildings.isNotEmpty) {
        chosen = buildings.firstWhere(
          (b) => b.id == (buildingId ?? state.selectedCatalogBuilding?.id),
          orElse: () => buildings.first,
        );
      }
      final rooms = chosen == null
          ? const <RoomEntity>[]
          : await getCatalogRooms(chosen.id);
      emit(
        state.copyWith(
          catalogBuildings: buildings,
          selectedCatalogBuilding: chosen,
          rooms: rooms,
          roomTypes: const [],
          isCatalogMode: true,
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

  Future<void> selectCatalogBuilding(BuildingCatalogItem building) async {
    final getCatalogRooms = _getRoomCatalog;
    if (getCatalogRooms == null) return;
    emit(
      state.copyWith(
        selectedCatalogBuilding: building,
        clearRoomTypeFilter: true,
        isLoading: true,
        errorMessage: null,
      ),
    );
    try {
      final rooms = await getCatalogRooms(building.id);
      emit(state.copyWith(rooms: rooms, isLoading: false));
    } catch (err) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
    }
  }

  Future<void> applyStatusFilter(String? status) async {
    emit(
      state.copyWith(statusFilter: status, clearStatusFilter: status == null),
    );
    if (!state.isCatalogMode) {
      await loadAll(physicalStatus: status);
    }
  }

  void applyRoomTypeFilter(String? typeIdOrName) {
    emit(
      state.copyWith(
        roomTypeFilter: typeIdOrName,
        clearRoomTypeFilter: typeIdOrName == null,
      ),
    );
  }

  void applySearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  Future<bool> addRoomType({
    required String name,
    required List<String> facilities,
  }) async {
    try {
      await _createRoomType(name: name, facilities: facilities);
      await loadAll();
      return true;
    } catch (err) {
      emit(state.copyWith(errorMessage: extractServerErrorMessage(err)));
      return false;
    }
  }

  Future<bool> editRoomType({
    required String id,
    required String name,
    required List<String> facilities,
  }) async {
    final useCase = _updateRoomType;
    if (useCase == null) return false;
    try {
      await useCase(id: id, name: name, facilities: facilities);
      await loadAll();
      return true;
    } catch (err) {
      emit(state.copyWith(errorMessage: extractServerErrorMessage(err)));
      return false;
    }
  }

  Future<bool> removeRoomType(String id) async {
    final useCase = _deleteRoomType;
    if (useCase == null) return false;
    try {
      await useCase(id);
      await loadAll();
      return true;
    } catch (err) {
      emit(state.copyWith(errorMessage: extractServerErrorMessage(err)));
      return false;
    }
  }

  Future<bool> addRoom({
    required String roomTypeId,
    required String roomNumber,
    required int floor,
    required int capacity,
    required String basePrice,
    String? description,
  }) async {
    try {
      await _createRoom(
        roomTypeId: roomTypeId,
        roomNumber: roomNumber,
        floor: floor,
        capacity: capacity,
        basePrice: basePrice,
        description: description,
      );
      await loadAll();
      return true;
    } catch (err) {
      emit(state.copyWith(errorMessage: extractServerErrorMessage(err)));
      return false;
    }
  }

  Future<bool> batchGenerateRooms({
    required String roomTypeId,
    required String prefix,
    required int startNumber,
    required int count,
    required int floor,
    required int capacity,
    required String basePrice,
    String? description,
  }) async {
    final useCase = _batchCreateRooms;
    if (useCase == null) return false;
    try {
      await useCase(
        roomTypeId: roomTypeId,
        prefix: prefix,
        startNumber: startNumber,
        count: count,
        floor: floor,
        capacity: capacity,
        basePrice: basePrice,
        description: description,
      );
      await loadAll();
      return true;
    } catch (err) {
      emit(state.copyWith(errorMessage: extractServerErrorMessage(err)));
      return false;
    }
  }

  Future<void> togglePhysicalStatus(RoomEntity room) async {
    final nextStatus = room.physicalStatus == 'available'
        ? 'under_maintenance'
        : 'available';
    try {
      await _updateRoomStatus(room.id, nextStatus);
      await loadAll();
    } catch (err) {
      emit(state.copyWith(errorMessage: extractServerErrorMessage(err)));
    }
  }

  Future<bool> removeRoom(String roomId) async {
    final useCase = _deleteRoom;
    if (useCase == null) return false;
    try {
      await useCase(roomId);
      await loadAll();
      return true;
    } catch (err) {
      emit(state.copyWith(errorMessage: extractServerErrorMessage(err)));
      return false;
    }
  }
}
