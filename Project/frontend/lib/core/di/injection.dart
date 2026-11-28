import 'package:get_it/get_it.dart';
import '../../modules/auth/data/datasources/auth_remote_datasource.dart';
import '../../modules/auth/data/datasources/rbac_remote_datasource.dart';
import '../../modules/auth/data/repositories/auth_repository_impl.dart';
import '../../modules/auth/data/repositories/rbac_repository_impl.dart';
import '../../modules/auth/domain/repositories/auth_repository.dart';
import '../../modules/auth/domain/repositories/rbac_repository.dart';
import '../../modules/auth/domain/usecases/assign_user_role_usecase.dart';
import '../../modules/auth/domain/usecases/create_custom_role_usecase.dart';
import '../../modules/auth/domain/usecases/create_staff_usecase.dart';
import '../../modules/auth/domain/usecases/delete_custom_role_usecase.dart';
import '../../modules/auth/domain/usecases/get_current_user_usecase.dart';
import '../../modules/auth/domain/usecases/get_rbac_overview_usecase.dart';
import '../../modules/auth/domain/usecases/handle_oidc_callback_usecase.dart';
import '../../modules/auth/domain/usecases/logout_usecase.dart';
import '../../modules/auth/domain/usecases/start_oidc_login_usecase.dart';
import '../../modules/auth/domain/usecases/update_profile_usecase.dart';
import '../../modules/auth/domain/usecases/update_role_permissions_usecase.dart';
import '../../modules/auth/presentation/bloc/auth_bloc.dart';
import '../../modules/auth/presentation/cubit/profile_cubit.dart';
import '../../modules/auth/presentation/cubit/rbac_cubit.dart';
import '../../modules/building/data/datasources/building_remote_datasource.dart';
import '../../modules/building/data/repositories/building_repository_impl.dart';
import '../../modules/building/domain/repositories/building_repository.dart';
import '../../modules/building/domain/usecases/create_building_usecase.dart';
import '../../modules/building/domain/usecases/get_building_catalog_usecase.dart';
import '../../modules/building/domain/usecases/get_building_settings_usecase.dart';
import '../../modules/building/domain/usecases/get_buildings_usecase.dart';
import '../../modules/building/domain/usecases/update_building_settings_usecase.dart';
import '../../modules/building/presentation/cubit/building_context_cubit.dart';
import '../../modules/building/presentation/cubit/building_settings_cubit.dart';
import '../../modules/lease/data/datasources/lease_remote_datasource.dart';
import '../../modules/lease/data/repositories/lease_repository_impl.dart';
import '../../modules/lease/domain/repositories/lease_repository.dart';
import '../../modules/lease/domain/usecases/create_occupancy_usecase.dart';
import '../../modules/lease/domain/usecases/get_my_occupancies_usecase.dart';
import '../../modules/lease/domain/usecases/get_occupancies_usecase.dart';
import '../../modules/lease/domain/usecases/get_occupancy_dashboard_usecase.dart';
import '../../modules/lease/domain/usecases/transition_occupancy_usecase.dart';
import '../../modules/lease/presentation/cubit/catalog_booking_cubit.dart';
import '../../modules/lease/presentation/cubit/dashboard_cubit.dart';
import '../../modules/lease/presentation/cubit/occupancy_cubit.dart';
import '../../modules/room/data/datasources/room_remote_datasource.dart';
import '../../modules/room/data/repositories/room_repository_impl.dart';
import '../../modules/room/domain/repositories/room_repository.dart';
import '../../modules/room/domain/usecases/create_room_type_usecase.dart';
import '../../modules/room/domain/usecases/create_room_usecase.dart';
import '../../modules/room/domain/usecases/get_room_catalog_usecase.dart';
import '../../modules/room/domain/usecases/get_room_types_usecase.dart';
import '../../modules/room/domain/usecases/get_rooms_usecase.dart';
import '../../modules/room/domain/usecases/room_management_usecases.dart';
import '../../modules/room/domain/usecases/update_room_status_usecase.dart';
import '../../modules/room/presentation/cubit/room_cubit.dart';
import '../../modules/room/presentation/cubit/room_detail_cubit.dart';
import '../auth/oidc_service.dart';
import '../network/dio_client.dart';
import '../network/token_storage.dart';

final sl = GetIt.instance;

void configureDependencies() {
  if (sl.isRegistered<TokenStorage>()) {
    return;
  }

  sl.registerLazySingleton<TokenStorage>(createPlatformTokenStorage);
  sl.registerLazySingleton<DioClient>(() => DioClient(sl<TokenStorage>()));
  sl.registerLazySingleton<OidcService>(
    () => OidcService(tokenStorage: sl<TokenStorage>()),
  );

  _registerAuth();
  _registerBuilding();
  _registerRoom();
  _registerLease();
}

void _registerAuth() {
  sl.registerLazySingleton(() => AuthRemoteDatasource(sl<DioClient>()));
  sl.registerLazySingleton(() => RbacRemoteDatasource(sl<DioClient>()));
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDatasource: sl<AuthRemoteDatasource>(),
      oidcService: sl<OidcService>(),
      tokenStorage: sl<TokenStorage>(),
    ),
  );
  sl.registerLazySingleton<RbacRepository>(
    () => RbacRepositoryImpl(sl<RbacRemoteDatasource>()),
  );

  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => StartOidcLoginUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(
    () => HandleOidcCallbackUseCase(sl<AuthRepository>()),
  );
  sl.registerLazySingleton(() => LogoutUseCase(sl<AuthRepository>()));

  sl.registerLazySingleton(() => UpdateProfileUseCase(sl<RbacRepository>()));
  sl.registerLazySingleton(() => GetRbacOverviewUseCase(sl<RbacRepository>()));
  sl.registerLazySingleton(() => CreateCustomRoleUseCase(sl<RbacRepository>()));
  sl.registerLazySingleton(() => DeleteCustomRoleUseCase(sl<RbacRepository>()));
  sl.registerLazySingleton(() => AssignUserRoleUseCase(sl<RbacRepository>()));
  sl.registerLazySingleton(() => CreateStaffUseCase(sl<RbacRepository>()));
  sl.registerLazySingleton(
    () => UpdateRolePermissionsUseCase(sl<RbacRepository>()),
  );

  sl.registerFactory(
    () => AuthBloc(
      getCurrentUser: sl<GetCurrentUserUseCase>(),
      startOidcLogin: sl<StartOidcLoginUseCase>(),
      handleOidcCallback: sl<HandleOidcCallbackUseCase>(),
      logout: sl<LogoutUseCase>(),
    ),
  );
  sl.registerFactory(() => ProfileCubit(sl<UpdateProfileUseCase>()));
  sl.registerFactory(
    () => RbacCubit(
      getOverview: sl<GetRbacOverviewUseCase>(),
      createRole: sl<CreateCustomRoleUseCase>(),
      deleteRole: sl<DeleteCustomRoleUseCase>(),
      assignRole: sl<AssignUserRoleUseCase>(),
      createStaff: sl<CreateStaffUseCase>(),
      updateRolePermissions: sl<UpdateRolePermissionsUseCase>(),
    ),
  );
}

void _registerBuilding() {
  sl.registerLazySingleton(() => BuildingRemoteDatasource(sl<DioClient>()));
  sl.registerLazySingleton<BuildingRepository>(
    () => BuildingRepositoryImpl(sl<BuildingRemoteDatasource>()),
  );

  sl.registerLazySingleton(() => GetBuildingsUseCase(sl<BuildingRepository>()));
  sl.registerLazySingleton(
    () => GetBuildingCatalogUseCase(sl<BuildingRepository>()),
  );
  sl.registerLazySingleton(
    () => CreateBuildingUseCase(sl<BuildingRepository>()),
  );
  sl.registerLazySingleton(
    () => GetBuildingSettingsUseCase(sl<BuildingRepository>()),
  );
  sl.registerLazySingleton(
    () => UpdateBuildingSettingsUseCase(sl<BuildingRepository>()),
  );

  sl.registerFactory(
    () => BuildingContextCubit(
      getBuildings: sl<GetBuildingsUseCase>(),
      createBuilding: sl<CreateBuildingUseCase>(),
      tokenStorage: sl<TokenStorage>(),
    ),
  );
  sl.registerFactory(
    () => BuildingSettingsCubit(
      getSettings: sl<GetBuildingSettingsUseCase>(),
      updateSettings: sl<UpdateBuildingSettingsUseCase>(),
    ),
  );
}

void _registerRoom() {
  sl.registerLazySingleton(() => RoomRemoteDatasource(sl<DioClient>()));
  sl.registerLazySingleton<RoomRepository>(
    () => RoomRepositoryImpl(sl<RoomRemoteDatasource>()),
  );

  sl.registerLazySingleton(() => GetRoomTypesUseCase(sl<RoomRepository>()));
  sl.registerLazySingleton(() => CreateRoomTypeUseCase(sl<RoomRepository>()));
  sl.registerLazySingleton(() => GetRoomsUseCase(sl<RoomRepository>()));
  sl.registerLazySingleton(() => CreateRoomUseCase(sl<RoomRepository>()));
  sl.registerLazySingleton(() => UpdateRoomStatusUseCase(sl<RoomRepository>()));
  sl.registerLazySingleton(() => GetRoomCatalogUseCase(sl<RoomRepository>()));
  sl.registerLazySingleton(() => GetRoomDetailUseCase(sl<RoomRepository>()));
  sl.registerLazySingleton(() => UpdateRoomUseCase(sl<RoomRepository>()));
  sl.registerLazySingleton(() => DeleteRoomUseCase(sl<RoomRepository>()));
  sl.registerLazySingleton(() => BatchCreateRoomsUseCase(sl<RoomRepository>()));
  sl.registerLazySingleton(() => UpdateRoomTypeUseCase(sl<RoomRepository>()));
  sl.registerLazySingleton(() => DeleteRoomTypeUseCase(sl<RoomRepository>()));
  sl.registerLazySingleton(() => UploadRoomImageUseCase(sl<RoomRepository>()));
  sl.registerLazySingleton(() => DeleteRoomImageUseCase(sl<RoomRepository>()));

  sl.registerFactory(
    () => RoomCubit(
      getRoomTypes: sl<GetRoomTypesUseCase>(),
      createRoomType: sl<CreateRoomTypeUseCase>(),
      getRooms: sl<GetRoomsUseCase>(),
      createRoom: sl<CreateRoomUseCase>(),
      updateRoomStatus: sl<UpdateRoomStatusUseCase>(),
      updateRoomType: sl<UpdateRoomTypeUseCase>(),
      deleteRoomType: sl<DeleteRoomTypeUseCase>(),
      batchCreateRooms: sl<BatchCreateRoomsUseCase>(),
      deleteRoom: sl<DeleteRoomUseCase>(),
      getBuildingCatalog: sl<GetBuildingCatalogUseCase>(),
      getRoomCatalog: sl<GetRoomCatalogUseCase>(),
    ),
  );
  sl.registerFactory(
    () => RoomDetailCubit(
      getRoomDetail: sl<GetRoomDetailUseCase>(),
      updateRoomStatus: sl<UpdateRoomStatusUseCase>(),
      uploadRoomImage: sl<UploadRoomImageUseCase>(),
      deleteRoomImage: sl<DeleteRoomImageUseCase>(),
      deleteRoom: sl<DeleteRoomUseCase>(),
      createOccupancy: sl<CreateOccupancyUseCase>(),
      getBuildingCatalog: sl<GetBuildingCatalogUseCase>(),
      getRbacOverview: sl<GetRbacOverviewUseCase>(),
    ),
  );
}

void _registerLease() {
  sl.registerLazySingleton(() => LeaseRemoteDatasource(sl<DioClient>()));
  sl.registerLazySingleton<LeaseRepository>(
    () => LeaseRepositoryImpl(sl<LeaseRemoteDatasource>()),
  );

  sl.registerLazySingleton(
    () => GetOccupancyDashboardUseCase(sl<LeaseRepository>()),
  );
  sl.registerLazySingleton(() => GetOccupanciesUseCase(sl<LeaseRepository>()));
  sl.registerLazySingleton(
    () => GetMyOccupanciesUseCase(sl<LeaseRepository>()),
  );
  sl.registerLazySingleton(() => CreateOccupancyUseCase(sl<LeaseRepository>()));
  sl.registerLazySingleton(
    () => TransitionOccupancyUseCase(sl<LeaseRepository>()),
  );

  sl.registerFactory(
    () => DashboardCubit(
      getDashboard: sl<GetOccupancyDashboardUseCase>(),
      getMyOccupancies: sl<GetMyOccupanciesUseCase>(),
    ),
  );
  sl.registerFactory(
    () => OccupancyCubit(
      getOccupancies: sl<GetOccupanciesUseCase>(),
      transitionOccupancy: sl<TransitionOccupancyUseCase>(),
      getMyOccupancies: sl<GetMyOccupanciesUseCase>(),
      createOccupancy: sl<CreateOccupancyUseCase>(),
      getRooms: sl<GetRoomsUseCase>(),
      getRbacOverview: sl<GetRbacOverviewUseCase>(),
    ),
  );
  sl.registerFactory(
    () => CatalogBookingCubit(
      getBuildingCatalog: sl<GetBuildingCatalogUseCase>(),
      getRoomCatalog: sl<GetRoomCatalogUseCase>(),
      getMyOccupancies: sl<GetMyOccupanciesUseCase>(),
      createOccupancy: sl<CreateOccupancyUseCase>(),
      transitionOccupancy: sl<TransitionOccupancyUseCase>(),
    ),
  );
}
