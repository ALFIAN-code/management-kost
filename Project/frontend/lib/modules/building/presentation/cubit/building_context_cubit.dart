import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/dio_error_parser.dart';
import '../../../../core/network/token_storage.dart';
import '../../domain/entities/building.dart';
import '../../domain/usecases/create_building_usecase.dart';
import '../../domain/usecases/get_buildings_usecase.dart';

class BuildingContextState extends Equatable {
  const BuildingContextState({
    this.buildings = const [],
    this.activeBuilding,
    this.isLoading = false,
    this.errorMessage,
  });

  final List<BuildingEntity> buildings;
  final BuildingEntity? activeBuilding;
  final bool isLoading;
  final String? errorMessage;

  BuildingContextState copyWith({
    List<BuildingEntity>? buildings,
    BuildingEntity? activeBuilding,
    bool? isLoading,
    String? errorMessage,
  }) {
    return BuildingContextState(
      buildings: buildings ?? this.buildings,
      activeBuilding: activeBuilding ?? this.activeBuilding,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    buildings,
    activeBuilding,
    isLoading,
    errorMessage,
  ];
}

class BuildingContextCubit extends Cubit<BuildingContextState> {
  BuildingContextCubit({
    required GetBuildingsUseCase getBuildings,
    required CreateBuildingUseCase createBuilding,
    required TokenStorage tokenStorage,
  }) : _getBuildings = getBuildings,
       _createBuilding = createBuilding,
       _tokenStorage = tokenStorage,
       super(const BuildingContextState());

  final GetBuildingsUseCase _getBuildings;
  final CreateBuildingUseCase _createBuilding;
  final TokenStorage _tokenStorage;

  Future<void> loadBuildings() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final list = await _getBuildings();
      final savedId = await _tokenStorage.getActiveBuildingId();
      BuildingEntity? selected;
      if (list.isNotEmpty) {
        selected = list.firstWhere(
          (b) => b.id == savedId,
          orElse: () => list.first,
        );
        await _tokenStorage.saveActiveBuildingId(selected.id);
      } else {
        await _tokenStorage.saveActiveBuildingId(null);
      }
      emit(
        BuildingContextState(
          buildings: list,
          activeBuilding: selected,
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

  Future<void> selectBuilding(BuildingEntity building) async {
    await _tokenStorage.saveActiveBuildingId(building.id);
    emit(state.copyWith(activeBuilding: building, errorMessage: null));
  }

  Future<bool> createNewBuilding({
    required String code,
    required String name,
    required String address,
  }) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final created = await _createBuilding(
        code: code,
        name: name,
        address: address,
      );
      await _tokenStorage.saveActiveBuildingId(created.id);
      await loadBuildings();
      return true;
    } catch (err) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
      return false;
    }
  }

  Future<bool> updateExistingBuilding({
    required String id,
    String? code,
    String? name,
    String? address,
  }) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      await _createBuilding.repository.updateBuilding(
        id: id,
        code: code,
        name: name,
        address: address,
      );
      await loadBuildings();
      return true;
    } catch (err) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
      return false;
    }
  }

  void clear() {
    emit(const BuildingContextState());
  }
}
