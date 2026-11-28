import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:kost_management_web/core/network/token_storage.dart';
import 'package:kost_management_web/modules/auth/domain/entities/auth_user.dart';
import 'package:kost_management_web/modules/auth/domain/entities/rbac_entities.dart';
import 'package:kost_management_web/modules/auth/domain/repositories/auth_repository.dart';
import 'package:kost_management_web/modules/auth/domain/repositories/rbac_repository.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/assign_user_role_usecase.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/create_custom_role_usecase.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/create_staff_usecase.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/delete_custom_role_usecase.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/get_rbac_overview_usecase.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/handle_oidc_callback_usecase.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/logout_usecase.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/start_oidc_login_usecase.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/update_profile_usecase.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/update_role_permissions_usecase.dart';
import 'package:kost_management_web/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:kost_management_web/modules/auth/presentation/bloc/auth_event.dart';
import 'package:kost_management_web/modules/auth/presentation/bloc/auth_state.dart';
import 'package:kost_management_web/modules/auth/presentation/cubit/profile_cubit.dart';
import 'package:kost_management_web/modules/auth/presentation/cubit/rbac_cubit.dart';
import 'package:kost_management_web/modules/building/domain/entities/building.dart';
import 'package:kost_management_web/modules/building/domain/repositories/building_repository.dart';
import 'package:kost_management_web/modules/building/domain/usecases/create_building_usecase.dart';
import 'package:kost_management_web/modules/building/domain/usecases/get_building_catalog_usecase.dart';
import 'package:kost_management_web/modules/building/domain/usecases/get_building_settings_usecase.dart';
import 'package:kost_management_web/modules/building/domain/usecases/get_buildings_usecase.dart';
import 'package:kost_management_web/modules/building/domain/usecases/update_building_settings_usecase.dart';
import 'package:kost_management_web/modules/building/presentation/cubit/building_context_cubit.dart';
import 'package:kost_management_web/modules/building/presentation/cubit/building_settings_cubit.dart';
import 'package:kost_management_web/modules/lease/domain/entities/occupancy.dart';
import 'package:kost_management_web/modules/lease/domain/repositories/lease_repository.dart';
import 'package:kost_management_web/modules/lease/domain/usecases/create_occupancy_usecase.dart';
import 'package:kost_management_web/modules/lease/domain/usecases/get_my_occupancies_usecase.dart';
import 'package:kost_management_web/modules/lease/domain/usecases/get_occupancies_usecase.dart';
import 'package:kost_management_web/modules/lease/domain/usecases/get_occupancy_dashboard_usecase.dart';
import 'package:kost_management_web/modules/lease/domain/usecases/transition_occupancy_usecase.dart';
import 'package:kost_management_web/modules/lease/presentation/cubit/catalog_booking_cubit.dart';
import 'package:kost_management_web/modules/lease/presentation/cubit/dashboard_cubit.dart';
import 'package:kost_management_web/modules/lease/presentation/cubit/occupancy_cubit.dart';
import 'package:kost_management_web/modules/room/domain/entities/room.dart';
import 'package:kost_management_web/modules/room/domain/repositories/room_repository.dart';
import 'package:kost_management_web/modules/room/domain/usecases/create_room_type_usecase.dart';
import 'package:kost_management_web/modules/room/domain/usecases/create_room_usecase.dart';
import 'package:kost_management_web/modules/room/domain/usecases/get_room_catalog_usecase.dart';
import 'package:kost_management_web/modules/room/domain/usecases/get_room_types_usecase.dart';
import 'package:kost_management_web/modules/room/domain/usecases/get_rooms_usecase.dart';
import 'package:kost_management_web/modules/room/domain/usecases/room_management_usecases.dart';
import 'package:kost_management_web/modules/room/domain/usecases/update_room_status_usecase.dart';
import 'package:kost_management_web/modules/room/presentation/cubit/room_cubit.dart';
import 'package:kost_management_web/modules/room/presentation/cubit/room_detail_cubit.dart';

class _StubAuthRepo implements AuthRepository {
  bool failCallback = false;
  @override
  Future<AuthUser> handleOidcCallback(String code) async {
    if (failCallback) throw Exception('Invalid code');
    return const AuthUser(
      id: 'u1',
      keycloakSub: 'sub1',
      email: 'owner@kost.local',
      name: 'Owner',
      isOwner: true,
      roles: [],
      accessibleBuildingIds: [],
    );
  }

  @override
  Future<void> logout() async {}
  @override
  Future<AuthUser?> restoreSession() async => null;
  @override
  Future<void> startOidcLogin() async {}
}

class _StubBuildingRepo implements BuildingRepository {
  final buildings = <BuildingEntity>[
    const BuildingEntity(
      id: 'b1',
      code: 'GDG-A',
      name: 'Melati',
      address: 'Jl. A',
      totalRooms: 2,
    ),
    const BuildingEntity(
      id: 'b2',
      code: 'GDG-B',
      name: 'Cendana',
      address: 'Jl. B',
      totalRooms: 1,
    ),
  ];

  @override
  Future<BuildingEntity> createBuilding({
    required String code,
    required String name,
    required String address,
  }) async {
    final item = BuildingEntity(
      id: 'b3',
      code: code,
      name: name,
      address: address,
      totalRooms: 0,
    );
    buildings.add(item);
    return item;
  }

  @override
  Future<BuildingEntity> updateBuilding({
    required String id,
    String? code,
    String? name,
    String? address,
  }) async {
    final idx = buildings.indexWhere((b) => b.id == id);
    final existing = buildings[idx];
    final updated = BuildingEntity(
      id: existing.id,
      code: code ?? existing.code,
      name: name ?? existing.name,
      address: address ?? existing.address,
      totalRooms: existing.totalRooms,
    );
    buildings[idx] = updated;
    return updated;
  }

  @override
  Future<List<BuildingEntity>> getBuildings() async => List.of(buildings);

  @override
  Future<List<BuildingCatalogItem>> getCatalog() async => const [
    BuildingCatalogItem(
      id: 'b1',
      code: 'GDG-A',
      name: 'Melati',
      address: 'Jl. A',
      totalRooms: 2,
      policy: BuildingPolicyBrief(
        bookingPolicy: 'SELF_SERVICE_APPROVAL',
        minRentalMonths: 3,
        bookingFeeMode: 'FIXED_DP',
        dpAmount: '250000.00',
        isFinanceActive: true,
      ),
    ),
  ];

  @override
  Future<BuildingSettingsEntity> getSettings(String buildingId) async =>
      const BuildingSettingsEntity(
        id: 's1',
        bookingPolicy: 'SELF_SERVICE_APPROVAL',
        minRentalMonths: 3,
        bookingFeeMode: 'FIXED_DP',
        dpAmount: '250000.00',
        dpExpiryHours: 24,
        settlementLeadDays: 3,
        cancellationGraceDays: 14,
        cancellationFeeType: 'PERCENTAGE',
        cancellationFeeValue: '10.00',
        lateCancellationPolicy: 'FORFEIT',
        isFinanceActive: true,
        isMaintenanceActive: true,
        isGuestActive: true,
        isInventoryActive: true,
        isNotificationActive: true,
        isAiActive: true,
        fineDailyRate: '25000.00',
        autoInvoiceLeadDays: 7,
      );

  @override
  Future<BuildingSettingsEntity> updateSettings(
    String buildingId,
    Map<String, dynamic> payload,
  ) async => (await getSettings(
    buildingId,
  )).copyWith(isFinanceActive: payload['isFinanceActive'] as bool?);
}

class _StubRoomRepo implements RoomRepository {
  String lastStatusUpdated = '';
  @override
  Future<RoomEntity> createRoom({
    required String roomTypeId,
    required String roomNumber,
    required int floor,
    required int capacity,
    required String basePrice,
    String? description,
  }) async => RoomEntity(
    id: 'r2',
    buildingId: 'b1',
    roomNumber: roomNumber,
    floor: floor,
    capacity: capacity,
    physicalStatus: 'available',
    basePrice: basePrice,
    roomTypeName: 'Deluxe AC',
  );

  @override
  Future<RoomTypeEntity> createRoomType({
    required String name,
    required List<String> facilities,
  }) async => RoomTypeEntity(
    id: 'rt1',
    buildingId: 'b1',
    name: name,
    facilities: facilities,
  );

  @override
  Future<List<RoomEntity>> getPublicCatalog(String buildingId) async =>
      getRooms();

  @override
  Future<List<RoomTypeEntity>> getRoomTypes() async => const [
    RoomTypeEntity(
      id: 'rt1',
      buildingId: 'b1',
      name: 'Deluxe AC',
      facilities: ['AC'],
    ),
  ];

  @override
  Future<List<RoomEntity>> getRooms({
    int? floor,
    String? roomTypeId,
    String? physicalStatus,
    String? query,
  }) async => const [
    RoomEntity(
      id: 'r1',
      buildingId: 'b1',
      roomTypeId: 'rt1',
      roomNumber: 'A101',
      floor: 1,
      capacity: 1,
      physicalStatus: 'available',
      basePrice: '1500000.00',
      roomTypeName: 'Deluxe AC',
      facilities: ['AC'],
    ),
  ];

  @override
  Future<RoomEntity> getRoomById(
    String roomId, {
    String? catalogBuildingId,
  }) async => (await getRooms()).first;

  @override
  Future<List<RoomEntity>> batchCreateRooms({
    required String roomTypeId,
    required String prefix,
    required int startNumber,
    required int count,
    required int floor,
    required int capacity,
    required String basePrice,
    String? description,
  }) async => [
    for (var i = 0; i < count; i++)
      RoomEntity(
        id: 'batch-$i',
        buildingId: 'b1',
        roomTypeId: roomTypeId,
        roomNumber: '$prefix${startNumber + i}',
        floor: floor,
        capacity: capacity,
        physicalStatus: 'available',
        basePrice: basePrice,
        roomTypeName: 'Deluxe AC',
      ),
  ];

  @override
  Future<RoomImageEntity> uploadRoomImage({
    required String roomId,
    required Uint8List bytes,
    required String filename,
    bool isPrimary = false,
  }) async => const RoomImageEntity(
    id: 'img-1',
    imageUrl: '/uploads/rooms/img.png',
    isPrimary: true,
    sortOrder: 0,
  );

  @override
  Future<void> deleteRoomImage(String roomId, String imageId) async {}

  @override
  Future<void> deleteRoom(String roomId) async {}

  @override
  Future<RoomEntity> updateRoom({
    required String roomId,
    String? roomTypeId,
    String? roomNumber,
    int? floor,
    int? capacity,
    String? basePrice,
    String? physicalStatus,
    String? description,
  }) async => (await getRooms()).first;

  @override
  Future<RoomTypeEntity> updateRoomType({
    required String id,
    required String name,
    required List<String> facilities,
  }) async => RoomTypeEntity(
    id: id,
    buildingId: 'b1',
    name: name,
    facilities: facilities,
  );

  @override
  Future<void> deleteRoomType(String id) async {}

  @override
  Future<RoomEntity> updateRoomPhysicalStatus(
    String roomId,
    String physicalStatus,
  ) async {
    lastStatusUpdated = physicalStatus;
    return RoomEntity(
      id: roomId,
      buildingId: 'b1',
      roomNumber: 'A101',
      floor: 1,
      capacity: 1,
      physicalStatus: physicalStatus,
      basePrice: '1500000.00',
      roomTypeName: 'Deluxe AC',
    );
  }
}

class _StubLeaseRepo implements LeaseRepository {
  bool rejectCreate = false;
  String? lastAction;

  OccupancyEntity _sample(String status) => OccupancyEntity(
    id: 'occ-1',
    buildingId: 'b1',
    roomId: 'r1',
    primaryUserId: 'u1',
    startDate: '2026-12-01',
    endDate: '2027-03-01',
    status: status,
    agreedPrice: '1500000.00',
  );

  @override
  Future<OccupancyEntity> approveOccupancy(String id) async {
    lastAction = 'approve';
    return _sample('reserved');
  }

  @override
  Future<OccupancyEntity> cancelOccupancy(String id) async {
    lastAction = 'cancel';
    return _sample('cancelled');
  }

  @override
  Future<OccupancyEntity> checkInOccupancy(String id) async {
    lastAction = 'checkIn';
    return _sample('active');
  }

  @override
  Future<OccupancyEntity> checkOutOccupancy(String id) async {
    lastAction = 'checkOut';
    return _sample('completed');
  }

  @override
  Future<OccupancyEntity> rejectOccupancy(String id) async {
    lastAction = 'reject';
    return _sample('rejected');
  }

  @override
  Future<OccupancyEntity> createOccupancy({
    String? buildingId,
    required String roomId,
    required String startDate,
    required int durationMonths,
    String? primaryUserId,
  }) async {
    if (rejectCreate) throw Exception('Minimal sewa 3 bulan');
    return _sample('pending_approval');
  }

  @override
  Future<OccupancyDashboardData> getDashboard() async =>
      const OccupancyDashboardData(
        summary: OccupancyDashboardSummary(
          totalRooms: 1,
          occupiedRooms: 0,
          reservedRooms: 0,
          availableRooms: 1,
          underMaintenanceRooms: 0,
          occupancyRate: 0,
        ),
        units: [],
      );

  @override
  Future<List<OccupancyEntity>> getMyOccupancies() async => [
    _sample('pending_approval'),
  ];

  @override
  Future<List<OccupancyEntity>> getOccupancies({String? status}) async => [
    _sample('reserved'),
  ];
}

class _StubRbacRepo implements RbacRepository {
  @override
  Future<void> assignRole({
    required String userId,
    required String roleId,
    String? buildingId,
  }) async {}

  @override
  Future<RbacRole> createRole({
    required String name,
    required String displayName,
    String? description,
    required List<String> permissionIds,
  }) async => RbacRole(
    id: 'role-2',
    name: name,
    displayName: displayName,
    isSystem: false,
  );

  @override
  Future<void> createStaff({
    required String name,
    required String email,
    required String password,
    String? phone,
    required String roleId,
    String? buildingId,
  }) async {}

  @override
  Future<void> deleteRole(String roleId) async {}

  @override
  Future<RbacRole> updateRolePermissions({
    required String roleId,
    required List<String> permissionIds,
  }) async => RbacRole(
    id: roleId,
    name: 'security',
    displayName: 'Satpam',
    isSystem: false,
    permissions: const [
      PermissionItem(id: 'p1', name: 'room:read', module: 'room'),
    ],
  );

  @override
  Future<List<PermissionItem>> getPermissions() async => const [
    PermissionItem(id: 'p1', name: 'room:read', module: 'room'),
  ];

  @override
  Future<List<RbacRole>> getRoles() async => const [
    RbacRole(
      id: 'role-1',
      name: 'owner',
      displayName: 'Pemilik Kost',
      isSystem: true,
    ),
  ];

  @override
  Future<List<ManagedUser>> getUsers() async => const [
    ManagedUser(
      id: 'u1',
      name: 'Owner',
      email: 'owner@kost.local',
      isActive: true,
    ),
  ];

  @override
  Future<void> updateProfile(Map<String, dynamic> payload) async {}
}

void main() {
  test('DashboardCubit memuat dasbor staf dan ringkasan penghuni', () async {
    final leaseRepo = _StubLeaseRepo();
    final dashboardCubit = DashboardCubit(
      getDashboard: GetOccupancyDashboardUseCase(leaseRepo),
      getMyOccupancies: GetMyOccupanciesUseCase(leaseRepo),
    );

    await dashboardCubit.loadStaffDashboard();
    expect(dashboardCubit.state.dashboard?.summary.totalRooms, 1);

    await dashboardCubit.loadResidentSummary();
    expect(dashboardCubit.state.myOccupancies.length, 1);

    await dashboardCubit.close();
  });

  test('AuthBloc menangani callback sukses, gagal, dan logout', () async {
    final repo = _StubAuthRepo();
    final bloc = AuthBloc(
      getCurrentUser: GetCurrentUserUseCase(repo),
      startOidcLogin: StartOidcLoginUseCase(repo),
      handleOidcCallback: HandleOidcCallbackUseCase(repo),
      logout: LogoutUseCase(repo),
    );

    bloc.add(const AuthCallbackReceived('code-123'));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.status, AuthStatus.authenticated);

    bloc.add(const AuthLogoutRequested());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.status, AuthStatus.unauthenticated);

    repo.failCallback = true;
    bloc.add(const AuthCallbackReceived('bad'));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.status, AuthStatus.failure);
    await bloc.close();
  });

  test(
    'BuildingContextCubit & BuildingSettingsCubit mengelola gedung & toggle',
    () async {
      final repo = _StubBuildingRepo();
      final storage = InMemoryTokenStorage();
      final ctxCubit = BuildingContextCubit(
        getBuildings: GetBuildingsUseCase(repo),
        createBuilding: CreateBuildingUseCase(repo),
        tokenStorage: storage,
      );

      await ctxCubit.loadBuildings();
      expect(ctxCubit.state.buildings.length, 2);
      expect(ctxCubit.state.activeBuilding?.id, 'b1');
      expect(await storage.getActiveBuildingId(), 'b1');

      await ctxCubit.selectBuilding(ctxCubit.state.buildings[1]);
      expect(await storage.getActiveBuildingId(), 'b2');

      final settingsCubit = BuildingSettingsCubit(
        getSettings: GetBuildingSettingsUseCase(repo),
        updateSettings: UpdateBuildingSettingsUseCase(repo),
      );
      await settingsCubit.load('b1');
      expect(settingsCubit.state.settings?.minRentalMonths, 3);
      await settingsCubit.save(
        'b1',
        settingsCubit.state.settings!.copyWith(isFinanceActive: false),
      );
      expect(settingsCubit.state.settings?.isFinanceActive, isFalse);

      expect(
        await ctxCubit.updateExistingBuilding(id: 'b1', name: 'Melati Baru'),
        isTrue,
      );
      expect(repo.buildings.first.name, 'Melati Baru');

      await ctxCubit.close();
      await settingsCubit.close();
    },
  );

  test(
    'RoomCubit & RoomDetailCubit mengelola batch, katalog, foto, dan sewa',
    () async {
      final repo = _StubRoomRepo();
      final leaseRepo = _StubLeaseRepo();
      final buildingRepo = _StubBuildingRepo();
      final rbacRepo = _StubRbacRepo();

      final cubit = RoomCubit(
        getRoomTypes: GetRoomTypesUseCase(repo),
        createRoomType: CreateRoomTypeUseCase(repo),
        getRooms: GetRoomsUseCase(repo),
        createRoom: CreateRoomUseCase(repo),
        updateRoomStatus: UpdateRoomStatusUseCase(repo),
        batchCreateRooms: BatchCreateRoomsUseCase(repo),
        getBuildingCatalog: GetBuildingCatalogUseCase(buildingRepo),
        getRoomCatalog: GetRoomCatalogUseCase(repo),
      );

      await cubit.loadAll();
      expect(cubit.state.rooms.length, 1);
      await cubit.togglePhysicalStatus(cubit.state.rooms.first);
      expect(repo.lastStatusUpdated, 'under_maintenance');
      expect(
        await cubit.batchGenerateRooms(
          roomTypeId: 'rt1',
          prefix: 'B-',
          startNumber: 201,
          count: 3,
          floor: 2,
          capacity: 1,
          basePrice: '1600000',
        ),
        isTrue,
      );

      await cubit.loadCatalog();
      expect(cubit.state.isCatalogMode, isTrue);
      expect(cubit.state.catalogBuildings.length, 1);

      final detailCubit = RoomDetailCubit(
        getRoomDetail: GetRoomDetailUseCase(repo),
        updateRoomStatus: UpdateRoomStatusUseCase(repo),
        uploadRoomImage: UploadRoomImageUseCase(repo),
        deleteRoomImage: DeleteRoomImageUseCase(repo),
        deleteRoom: DeleteRoomUseCase(repo),
        createOccupancy: CreateOccupancyUseCase(leaseRepo),
        getBuildingCatalog: GetBuildingCatalogUseCase(buildingRepo),
        getRbacOverview: GetRbacOverviewUseCase(rbacRepo),
      );
      await detailCubit.load(roomId: 'r1', canReadStaff: true);
      expect(detailCubit.state.room?.roomNumber, 'A101');
      expect(
        await detailCubit.uploadImage(
          bytes: Uint8List.fromList([1, 2, 3]),
          filename: 'foto.png',
          isPrimary: true,
        ),
        isTrue,
      );
      expect(
        await detailCubit.submitOccupancy(
          startDate: '2026-12-01',
          durationMonths: 3,
        ),
        isTrue,
      );

      await cubit.close();
      await detailCubit.close();
    },
  );

  test(
    'OccupancyCubit & CatalogBookingCubit mengelola booking dan aksi transisi',
    () async {
      final leaseRepo = _StubLeaseRepo();
      final buildingRepo = _StubBuildingRepo();
      final roomRepo = _StubRoomRepo();

      final occCubit = OccupancyCubit(
        getOccupancies: GetOccupanciesUseCase(leaseRepo),
        transitionOccupancy: TransitionOccupancyUseCase(leaseRepo),
      );
      await occCubit.load();
      await occCubit.runAction('occ-1', OccupancyTransitionAction.checkIn);
      expect(leaseRepo.lastAction, 'checkIn');

      final bookingCubit = CatalogBookingCubit(
        getBuildingCatalog: GetBuildingCatalogUseCase(buildingRepo),
        getRoomCatalog: GetRoomCatalogUseCase(roomRepo),
        getMyOccupancies: GetMyOccupanciesUseCase(leaseRepo),
        createOccupancy: CreateOccupancyUseCase(leaseRepo),
        transitionOccupancy: TransitionOccupancyUseCase(leaseRepo),
      );
      await bookingCubit.loadInitial();
      expect(bookingCubit.state.rooms.length, 1);

      final ok = await bookingCubit.bookRoom(
        buildingId: 'b1',
        roomId: 'r1',
        startDate: '2026-12-01',
        durationMonths: 3,
      );
      expect(ok, isTrue);

      leaseRepo.rejectCreate = true;
      final fail = await bookingCubit.bookRoom(
        buildingId: 'b1',
        roomId: 'r1',
        startDate: '2026-12-01',
        durationMonths: 1,
      );
      expect(fail, isFalse);
      expect(bookingCubit.state.errorMessage, isNotNull);

      await occCubit.close();
      await bookingCubit.close();
    },
  );

  test('RbacCubit & ProfileCubit memuat RBAC dan menyimpan profil', () async {
    final repo = _StubRbacRepo();
    final rbacCubit = RbacCubit(
      getOverview: GetRbacOverviewUseCase(repo),
      createRole: CreateCustomRoleUseCase(repo),
      deleteRole: DeleteCustomRoleUseCase(repo),
      assignRole: AssignUserRoleUseCase(repo),
      createStaff: CreateStaffUseCase(repo),
      updateRolePermissions: UpdateRolePermissionsUseCase(repo),
    );

    await rbacCubit.load();
    expect(rbacCubit.state.roles.length, 1);
    expect(
      await rbacCubit.createCustomRole(
        name: 'security',
        displayName: 'Satpam',
        permissionIds: ['p1'],
      ),
      isTrue,
    );
    expect(
      await rbacCubit.saveRolePermissions(
        roleId: 'role-2',
        permissionIds: ['p1'],
      ),
      isTrue,
    );

    final profileCubit = ProfileCubit(UpdateProfileUseCase(repo));
    expect(await profileCubit.save({'name': 'Owner Baru'}), isTrue);

    await rbacCubit.close();
    await profileCubit.close();
  });
}
