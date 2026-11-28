import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/dio_error_parser.dart';
import '../../data/models/building_model.dart';
import '../../domain/entities/building.dart';
import '../../domain/usecases/get_building_settings_usecase.dart';
import '../../domain/usecases/update_building_settings_usecase.dart';

class BuildingSettingsState extends Equatable {
  const BuildingSettingsState({
    this.settings,
    this.isLoading = false,
    this.isSaving = false,
    this.errorMessage,
    this.successMessage,
  });

  final BuildingSettingsEntity? settings;
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;
  final String? successMessage;

  BuildingSettingsState copyWith({
    BuildingSettingsEntity? settings,
    bool? isLoading,
    bool? isSaving,
    String? errorMessage,
    String? successMessage,
  }) {
    return BuildingSettingsState(
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
    settings,
    isLoading,
    isSaving,
    errorMessage,
    successMessage,
  ];
}

class BuildingSettingsCubit extends Cubit<BuildingSettingsState> {
  BuildingSettingsCubit({
    required GetBuildingSettingsUseCase getSettings,
    required UpdateBuildingSettingsUseCase updateSettings,
  }) : _getSettings = getSettings,
       _updateSettings = updateSettings,
       super(const BuildingSettingsState());

  final GetBuildingSettingsUseCase _getSettings;
  final UpdateBuildingSettingsUseCase _updateSettings;

  Future<void> load(String buildingId) async {
    emit(
      state.copyWith(isLoading: true, errorMessage: null, successMessage: null),
    );
    try {
      final result = await _getSettings(buildingId);
      emit(BuildingSettingsState(settings: result));
    } catch (err) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
    }
  }

  Future<void> save(String buildingId, BuildingSettingsEntity updated) async {
    emit(
      state.copyWith(isSaving: true, errorMessage: null, successMessage: null),
    );
    try {
      final saved = await _updateSettings(
        buildingId,
        BuildingModel.settingsToPayload(updated),
      );
      emit(
        BuildingSettingsState(
          settings: saved,
          successMessage:
              'Pengaturan gedung dan saklar modul berhasil disimpan',
        ),
      );
    } catch (err) {
      emit(
        state.copyWith(
          isSaving: false,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
    }
  }
}
