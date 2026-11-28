import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/dio_error_parser.dart';
import '../../domain/entities/occupancy.dart';
import '../../domain/usecases/get_my_occupancies_usecase.dart';
import '../../domain/usecases/get_occupancy_dashboard_usecase.dart';

class DashboardState extends Equatable {
  const DashboardState({
    this.dashboard,
    this.myOccupancies = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final OccupancyDashboardData? dashboard;
  final List<OccupancyEntity> myOccupancies;
  final bool isLoading;
  final String? errorMessage;

  @override
  List<Object?> get props => [
    dashboard,
    myOccupancies,
    isLoading,
    errorMessage,
  ];
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({
    required GetOccupancyDashboardUseCase getDashboard,
    required GetMyOccupanciesUseCase getMyOccupancies,
  }) : _getDashboard = getDashboard,
       _getMyOccupancies = getMyOccupancies,
       super(const DashboardState());

  final GetOccupancyDashboardUseCase _getDashboard;
  final GetMyOccupanciesUseCase _getMyOccupancies;

  Future<void> loadStaffDashboard() async {
    emit(const DashboardState(isLoading: true));
    try {
      final data = await _getDashboard();
      emit(DashboardState(dashboard: data));
    } catch (err) {
      emit(DashboardState(errorMessage: extractServerErrorMessage(err)));
    }
  }

  Future<void> loadResidentSummary() async {
    emit(const DashboardState(isLoading: true));
    try {
      final list = await _getMyOccupancies();
      emit(DashboardState(myOccupancies: list));
    } catch (err) {
      emit(DashboardState(errorMessage: extractServerErrorMessage(err)));
    }
  }
}
