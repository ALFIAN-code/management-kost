import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/dio_error_parser.dart';
import '../../../building/domain/entities/building.dart';
import '../../../building/domain/usecases/get_building_catalog_usecase.dart';
import '../../../room/domain/entities/room.dart';
import '../../../room/domain/usecases/get_room_catalog_usecase.dart';
import '../../domain/entities/occupancy.dart';
import '../../domain/usecases/create_occupancy_usecase.dart';
import '../../domain/usecases/get_my_occupancies_usecase.dart';
import '../../domain/usecases/transition_occupancy_usecase.dart';

class CatalogBookingState extends Equatable {
  const CatalogBookingState({
    this.buildings = const [],
    this.selectedBuilding,
    this.rooms = const [],
    this.myOccupancies = const [],
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
  });

  final List<BuildingCatalogItem> buildings;
  final BuildingCatalogItem? selectedBuilding;
  final List<RoomEntity> rooms;
  final List<OccupancyEntity> myOccupancies;
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;

  CatalogBookingState copyWith({
    List<BuildingCatalogItem>? buildings,
    BuildingCatalogItem? selectedBuilding,
    List<RoomEntity>? rooms,
    List<OccupancyEntity>? myOccupancies,
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
  }) {
    return CatalogBookingState(
      buildings: buildings ?? this.buildings,
      selectedBuilding: selectedBuilding ?? this.selectedBuilding,
      rooms: rooms ?? this.rooms,
      myOccupancies: myOccupancies ?? this.myOccupancies,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
    buildings,
    selectedBuilding,
    rooms,
    myOccupancies,
    isLoading,
    errorMessage,
    successMessage,
  ];
}

class CatalogBookingCubit extends Cubit<CatalogBookingState> {
  CatalogBookingCubit({
    required GetBuildingCatalogUseCase getBuildingCatalog,
    required GetRoomCatalogUseCase getRoomCatalog,
    required GetMyOccupanciesUseCase getMyOccupancies,
    required CreateOccupancyUseCase createOccupancy,
    required TransitionOccupancyUseCase transitionOccupancy,
  }) : _getBuildingCatalog = getBuildingCatalog,
       _getRoomCatalog = getRoomCatalog,
       _getMyOccupancies = getMyOccupancies,
       _createOccupancy = createOccupancy,
       _transitionOccupancy = transitionOccupancy,
       super(const CatalogBookingState());

  final GetBuildingCatalogUseCase _getBuildingCatalog;
  final GetRoomCatalogUseCase _getRoomCatalog;
  final GetMyOccupanciesUseCase _getMyOccupancies;
  final CreateOccupancyUseCase _createOccupancy;
  final TransitionOccupancyUseCase _transitionOccupancy;

  Future<void> loadInitial() async {
    emit(
      state.copyWith(isLoading: true, errorMessage: null, successMessage: null),
    );
    try {
      final buildings = await _getBuildingCatalog();
      final myOccs = await _getMyOccupancies();
      final selected = buildings.isNotEmpty ? buildings.first : null;
      final rooms = selected != null
          ? await _getRoomCatalog(selected.id)
          : const <RoomEntity>[];
      emit(
        CatalogBookingState(
          buildings: buildings,
          selectedBuilding: selected,
          rooms: rooms,
          myOccupancies: myOccs,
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

  Future<void> selectBuilding(BuildingCatalogItem building) async {
    emit(
      state.copyWith(
        selectedBuilding: building,
        isLoading: true,
        errorMessage: null,
        successMessage: null,
      ),
    );
    try {
      final rooms = await _getRoomCatalog(building.id);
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

  Future<bool> bookRoom({
    required String buildingId,
    required String roomId,
    required String startDate,
    required int durationMonths,
  }) async {
    emit(state.copyWith(errorMessage: null, successMessage: null));
    try {
      final created = await _createOccupancy(
        buildingId: buildingId,
        roomId: roomId,
        startDate: startDate,
        durationMonths: durationMonths,
      );
      final myOccs = await _getMyOccupancies();
      emit(
        state.copyWith(
          myOccupancies: myOccs,
          successMessage:
              'Pengajuan sewa berhasil dibuat (status: ${created.status})',
        ),
      );
      return true;
    } catch (err) {
      emit(state.copyWith(errorMessage: extractServerErrorMessage(err)));
      return false;
    }
  }

  Future<void> cancelMyOccupancy(String id) async {
    try {
      await _transitionOccupancy(id, OccupancyTransitionAction.cancel);
      final myOccs = await _getMyOccupancies();
      emit(
        state.copyWith(
          myOccupancies: myOccs,
          successMessage: 'Kontrak sewa berhasil dibatalkan',
        ),
      );
    } catch (err) {
      emit(state.copyWith(errorMessage: extractServerErrorMessage(err)));
    }
  }
}
