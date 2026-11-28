import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/dio_error_parser.dart';
import '../../../auth/domain/entities/rbac_entities.dart';
import '../../../auth/domain/usecases/get_rbac_overview_usecase.dart';
import '../../../room/domain/entities/room.dart';
import '../../../room/domain/usecases/get_rooms_usecase.dart';
import '../../domain/entities/occupancy.dart';
import '../../domain/usecases/create_occupancy_usecase.dart';
import '../../domain/usecases/get_my_occupancies_usecase.dart';
import '../../domain/usecases/get_occupancies_usecase.dart';
import '../../domain/usecases/transition_occupancy_usecase.dart';

class OccupancyListState extends Equatable {
  const OccupancyListState({
    this.items = const [],
    this.rooms = const [],
    this.users = const [],
    this.statusFilter,
    this.isMyMode = false,
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
  });

  final List<OccupancyEntity> items;
  final List<RoomEntity> rooms;
  final List<ManagedUser> users;
  final String? statusFilter;
  final bool isMyMode;
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;

  @override
  List<Object?> get props => [
    items,
    rooms,
    users,
    statusFilter,
    isMyMode,
    isLoading,
    errorMessage,
    successMessage,
  ];
}

class OccupancyCubit extends Cubit<OccupancyListState> {
  OccupancyCubit({
    required GetOccupanciesUseCase getOccupancies,
    required TransitionOccupancyUseCase transitionOccupancy,
    GetMyOccupanciesUseCase? getMyOccupancies,
    CreateOccupancyUseCase? createOccupancy,
    GetRoomsUseCase? getRooms,
    GetRbacOverviewUseCase? getRbacOverview,
  }) : _getOccupancies = getOccupancies,
       _transitionOccupancy = transitionOccupancy,
       _getMyOccupancies = getMyOccupancies,
       _createOccupancy = createOccupancy,
       _getRooms = getRooms,
       _getRbacOverview = getRbacOverview,
       super(const OccupancyListState());

  final GetOccupanciesUseCase _getOccupancies;
  final TransitionOccupancyUseCase _transitionOccupancy;
  final GetMyOccupanciesUseCase? _getMyOccupancies;
  final CreateOccupancyUseCase? _createOccupancy;
  final GetRoomsUseCase? _getRooms;
  final GetRbacOverviewUseCase? _getRbacOverview;

  Future<void> load({String? status, bool? myOnly}) async {
    final filter = status;
    final useMyOnly = myOnly ?? state.isMyMode;
    emit(
      OccupancyListState(
        items: state.items,
        rooms: state.rooms,
        users: state.users,
        statusFilter: filter,
        isMyMode: useMyOnly,
        isLoading: true,
      ),
    );
    try {
      late final List<OccupancyEntity> list;
      if (useMyOnly && _getMyOccupancies != null) {
        final mine = await _getMyOccupancies();
        list = filter == null
            ? mine
            : mine.where((e) => e.status == filter).toList();
      } else {
        list = await _getOccupancies(status: filter);
      }
      emit(
        OccupancyListState(
          items: list,
          rooms: state.rooms,
          users: state.users,
          statusFilter: filter,
          isMyMode: useMyOnly,
        ),
      );
    } catch (err) {
      emit(
        OccupancyListState(
          items: state.items,
          rooms: state.rooms,
          users: state.users,
          statusFilter: filter,
          isMyMode: useMyOnly,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
    }
  }

  Future<void> loadManualAssignOptions() async {
    try {
      var rooms = state.rooms;
      var users = state.users;
      if (_getRooms != null) {
        rooms = await _getRooms(physicalStatus: 'available');
      }
      if (_getRbacOverview != null) {
        final overview = await _getRbacOverview(includeUsers: true);
        users = overview.users;
      }
      emit(
        OccupancyListState(
          items: state.items,
          rooms: rooms,
          users: users,
          statusFilter: state.statusFilter,
          isMyMode: state.isMyMode,
        ),
      );
    } catch (_) {}
  }

  Future<bool> createManualOccupancy({
    required String buildingId,
    required String roomId,
    required String startDate,
    required int durationMonths,
    required String primaryUserId,
  }) async {
    final create = _createOccupancy;
    if (create == null) return false;
    try {
      await create(
        buildingId: buildingId,
        roomId: roomId,
        startDate: startDate,
        durationMonths: durationMonths,
        primaryUserId: primaryUserId,
      );
      await load(status: state.statusFilter, myOnly: state.isMyMode);
      emit(
        OccupancyListState(
          items: state.items,
          rooms: state.rooms,
          users: state.users,
          statusFilter: state.statusFilter,
          isMyMode: state.isMyMode,
          successMessage: 'Alokasi penghuni berhasil dibuat',
        ),
      );
      return true;
    } catch (err) {
      emit(
        OccupancyListState(
          items: state.items,
          rooms: state.rooms,
          users: state.users,
          statusFilter: state.statusFilter,
          isMyMode: state.isMyMode,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
      return false;
    }
  }

  Future<void> runAction(String id, OccupancyTransitionAction action) async {
    try {
      await _transitionOccupancy(id, action);
      await load(status: state.statusFilter, myOnly: state.isMyMode);
    } catch (err) {
      emit(
        OccupancyListState(
          items: state.items,
          rooms: state.rooms,
          users: state.users,
          statusFilter: state.statusFilter,
          isMyMode: state.isMyMode,
          errorMessage: extractServerErrorMessage(err),
        ),
      );
    }
  }
}
