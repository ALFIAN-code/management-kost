import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/dio_error_parser.dart';
import '../../domain/entities/occupancy.dart';
import '../../domain/usecases/get_occupancies_usecase.dart';
import '../../domain/usecases/transition_occupancy_usecase.dart';

class OccupancyListState extends Equatable {
  const OccupancyListState({
    this.items = const [],
    this.statusFilter,
    this.isLoading = false,
    this.errorMessage,
  });

  final List<OccupancyEntity> items;
  final String? statusFilter;
  final bool isLoading;
  final String? errorMessage;

  @override
  List<Object?> get props => [items, statusFilter, isLoading, errorMessage];
}

class OccupancyCubit extends Cubit<OccupancyListState> {
  OccupancyCubit({
    required GetOccupanciesUseCase getOccupancies,
    required TransitionOccupancyUseCase transitionOccupancy,
  }) : _getOccupancies = getOccupancies,
       _transitionOccupancy = transitionOccupancy,
       super(const OccupancyListState());

  final GetOccupanciesUseCase _getOccupancies;
  final TransitionOccupancyUseCase _transitionOccupancy;

  Future<void> load({String? status}) async {
    final filter = status;
    emit(
      OccupancyListState(
        items: state.items,
        statusFilter: filter,
        isLoading: true,
      ),
    );
    try {
      final list = await _getOccupancies(status: filter);
      emit(OccupancyListState(items: list, statusFilter: filter));
    } catch (err) {
      emit(
        OccupancyListState(
          items: state.items,
          statusFilter: filter,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
    }
  }

  Future<void> runAction(String id, OccupancyTransitionAction action) async {
    try {
      await _transitionOccupancy(id, action);
      await load(status: state.statusFilter);
    } catch (err) {
      emit(
        OccupancyListState(
          items: state.items,
          statusFilter: state.statusFilter,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
    }
  }
}
