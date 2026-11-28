import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/dio_error_parser.dart';
import '../../domain/entities/room.dart';
import '../../domain/usecases/create_room_type_usecase.dart';
import '../../domain/usecases/create_room_usecase.dart';
import '../../domain/usecases/get_room_types_usecase.dart';
import '../../domain/usecases/get_rooms_usecase.dart';
import '../../domain/usecases/update_room_status_usecase.dart';

class RoomState extends Equatable {
  const RoomState({
    this.roomTypes = const [],
    this.rooms = const [],
    this.statusFilter,
    this.isLoading = false,
    this.errorMessage,
  });

  final List<RoomTypeEntity> roomTypes;
  final List<RoomEntity> rooms;
  final String? statusFilter;
  final bool isLoading;
  final String? errorMessage;

  RoomState copyWith({
    List<RoomTypeEntity>? roomTypes,
    List<RoomEntity>? rooms,
    String? statusFilter,
    bool clearFilter = false,
    bool? isLoading,
    String? errorMessage,
  }) {
    return RoomState(
      roomTypes: roomTypes ?? this.roomTypes,
      rooms: rooms ?? this.rooms,
      statusFilter: clearFilter ? null : (statusFilter ?? this.statusFilter),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    roomTypes,
    rooms,
    statusFilter,
    isLoading,
    errorMessage,
  ];
}

class RoomCubit extends Cubit<RoomState> {
  RoomCubit({
    required GetRoomTypesUseCase getRoomTypes,
    required CreateRoomTypeUseCase createRoomType,
    required GetRoomsUseCase getRooms,
    required CreateRoomUseCase createRoom,
    required UpdateRoomStatusUseCase updateRoomStatus,
  }) : _getRoomTypes = getRoomTypes,
       _createRoomType = createRoomType,
       _getRooms = getRooms,
       _createRoom = createRoom,
       _updateRoomStatus = updateRoomStatus,
       super(const RoomState());

  final GetRoomTypesUseCase _getRoomTypes;
  final CreateRoomTypeUseCase _createRoomType;
  final GetRoomsUseCase _getRooms;
  final CreateRoomUseCase _createRoom;
  final UpdateRoomStatusUseCase _updateRoomStatus;

  Future<void> loadAll({String? physicalStatus}) async {
    final filter = physicalStatus ?? state.statusFilter;
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final results = await Future.wait([
        _getRoomTypes(),
        _getRooms(physicalStatus: filter),
      ]);
      emit(
        RoomState(
          roomTypes: results[0] as List<RoomTypeEntity>,
          rooms: results[1] as List<RoomEntity>,
          statusFilter: filter,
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

  Future<void> applyStatusFilter(String? status) async {
    emit(state.copyWith(statusFilter: status, clearFilter: status == null));
    await loadAll(physicalStatus: status);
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

  Future<void> togglePhysicalStatus(RoomEntity room) async {
    final next = room.physicalStatus == 'available'
        ? 'under_maintenance'
        : 'available';
    try {
      await _updateRoomStatus(room.id, next);
      await loadAll();
    } catch (err) {
      emit(state.copyWith(errorMessage: extractServerErrorMessage(err)));
    }
  }
}
