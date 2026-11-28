import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kost_management_web/core/di/injection.dart';
import 'package:kost_management_web/core/network/token_storage.dart';
import 'package:kost_management_web/core/router/app_router.dart';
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
import 'package:kost_management_web/modules/auth/presentation/cubit/profile_cubit.dart';
import 'package:kost_management_web/modules/auth/presentation/cubit/rbac_cubit.dart';
import 'package:kost_management_web/modules/auth/presentation/pages/profile_page.dart';
import 'package:kost_management_web/modules/auth/presentation/pages/rbac_page.dart';
import 'package:kost_management_web/modules/building/domain/entities/building.dart';
import 'package:kost_management_web/modules/building/domain/repositories/building_repository.dart';
import 'package:kost_management_web/modules/building/domain/usecases/create_building_usecase.dart';
import 'package:kost_management_web/modules/building/domain/usecases/get_building_catalog_usecase.dart';
import 'package:kost_management_web/modules/building/domain/usecases/get_building_settings_usecase.dart';
import 'package:kost_management_web/modules/building/domain/usecases/get_buildings_usecase.dart';
import 'package:kost_management_web/modules/building/domain/usecases/update_building_settings_usecase.dart';
import 'package:kost_management_web/modules/building/presentation/cubit/building_context_cubit.dart';
import 'package:kost_management_web/modules/building/presentation/cubit/building_settings_cubit.dart';
import 'package:kost_management_web/modules/building/presentation/pages/buildings_page.dart';
import 'package:kost_management_web/modules/lease/domain/entities/occupancy.dart';
import 'package:kost_management_web/modules/lease/domain/repositories/lease_repository.dart';
import 'package:kost_management_web/modules/lease/domain/usecases/create_occupancy_usecase.dart';
import 'package:kost_management_web/modules/lease/domain/usecases/get_my_occupancies_usecase.dart';
import 'package:kost_management_web/modules/lease/domain/usecases/get_occupancies_usecase.dart';
import 'package:kost_management_web/modules/lease/domain/usecases/get_occupancy_dashboard_usecase.dart';
import 'package:kost_management_web/modules/lease/domain/usecases/transition_occupancy_usecase.dart';
import 'package:kost_management_web/modules/lease/presentation/cubit/dashboard_cubit.dart';
import 'package:kost_management_web/modules/lease/presentation/cubit/occupancy_cubit.dart';
import 'package:kost_management_web/modules/lease/presentation/pages/occupancies_page.dart';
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
import 'package:kost_management_web/modules/room/presentation/pages/room_detail_page.dart';
import 'package:kost_management_web/modules/room/presentation/pages/room_form_page.dart';
import 'package:kost_management_web/modules/room/presentation/pages/rooms_page.dart';
import 'package:kost_management_web/modules/shared/presentation/widgets/app_empty_state.dart';
import 'package:kost_management_web/modules/shared/presentation/widgets/app_shell_scaffold.dart';

class _FakeAuthRepo implements AuthRepository {
  AuthUser current = const AuthUser(
    id: 'u1',
    keycloakSub: 'sub1',
    email: 'owner@kost.local',
    name: 'Pemilik Kost',
    isOwner: true,
    roles: [UserRoleSummary(roleName: 'owner')],
    accessibleBuildingIds: [],
    permissions: ['*'],
  );

  @override
  Future<AuthUser> handleOidcCallback(String code) =>
      throw UnimplementedError();
  @override
  Future<void> logout() async {}
  @override
  Future<AuthUser?> restoreSession() async => current;
  @override
  Future<void> startOidcLogin() async {}
}

class _FakeBuildingRepo implements BuildingRepository {
  bool returnEmptyBuildings = false;

  @override
  Future<BuildingEntity> createBuilding({
    required String code,
    required String name,
    required String address,
  }) => throw UnimplementedError();
  @override
  Future<BuildingEntity> updateBuilding({
    required String id,
    String? code,
    String? name,
    String? address,
  }) async => BuildingEntity(
    id: id,
    code: code ?? 'GDG-A',
    name: name ?? 'Kost Melati Utama',
    address: address ?? 'Jl. Sukolilo No. 12',
    totalRooms: 2,
  );
  @override
  Future<List<BuildingEntity>> getBuildings() async => returnEmptyBuildings
      ? const []
      : const [
          BuildingEntity(
            id: 'b1',
            code: 'GDG-A',
            name: 'Kost Melati Utama',
            address: 'Jl. Sukolilo No. 12',
            totalRooms: 2,
          ),
        ];
  @override
  Future<List<BuildingCatalogItem>> getCatalog() async => const [
    BuildingCatalogItem(
      id: 'b1',
      code: 'GDG-A',
      name: 'Kost Melati Utama',
      address: 'Jl. Sukolilo No. 12',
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
  ) => getSettings(buildingId);
}

class _FakeRoomRepo implements RoomRepository {
  static const _roomSample = RoomEntity(
    id: 'r1',
    buildingId: 'b1',
    roomTypeId: 'rt1',
    roomNumber: 'A101',
    floor: 1,
    capacity: 1,
    physicalStatus: 'available',
    basePrice: '1500000.00',
    roomTypeName: 'Deluxe AC',
    facilities: ['AC', 'WiFi'],
    description: 'Kamar nyaman menghadap taman',
  );

  @override
  Future<RoomEntity> createRoom({
    required String roomTypeId,
    required String roomNumber,
    required int floor,
    required int capacity,
    required String basePrice,
    String? description,
  }) async => _roomSample;
  @override
  Future<RoomTypeEntity> createRoomType({
    required String name,
    required List<String> facilities,
  }) => throw UnimplementedError();
  @override
  Future<List<RoomEntity>> getPublicCatalog(String buildingId) async => const [
    _roomSample,
  ];
  @override
  Future<List<RoomTypeEntity>> getRoomTypes() async => const [
    RoomTypeEntity(
      id: 'rt1',
      buildingId: 'b1',
      name: 'Deluxe AC',
      facilities: ['AC', 'WiFi'],
    ),
  ];
  @override
  Future<List<RoomEntity>> getRooms({
    int? floor,
    String? roomTypeId,
    String? physicalStatus,
    String? query,
  }) async => const [_roomSample];
  @override
  Future<RoomEntity> getRoomById(
    String roomId, {
    String? catalogBuildingId,
  }) async => _roomSample;
  @override
  Future<RoomEntity> updateRoomPhysicalStatus(
    String roomId,
    String physicalStatus,
  ) => throw UnimplementedError();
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
  }) async => _roomSample;
  @override
  Future<void> deleteRoom(String roomId) async {}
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
  }) async => const [_roomSample];
  @override
  Future<RoomTypeEntity> updateRoomType({
    required String id,
    required String name,
    required List<String> facilities,
  }) => throw UnimplementedError();
  @override
  Future<void> deleteRoomType(String id) async {}
  @override
  Future<RoomImageEntity> uploadRoomImage({
    required String roomId,
    required Uint8List bytes,
    required String filename,
    bool isPrimary = false,
  }) => throw UnimplementedError();
  @override
  Future<void> deleteRoomImage(String roomId, String imageId) async {}
}

class _FakeLeaseRepo implements LeaseRepository {
  @override
  Future<OccupancyEntity> approveOccupancy(String id) =>
      throw UnimplementedError();
  @override
  Future<OccupancyEntity> cancelOccupancy(String id) =>
      throw UnimplementedError();
  @override
  Future<OccupancyEntity> checkInOccupancy(String id) =>
      throw UnimplementedError();
  @override
  Future<OccupancyEntity> checkOutOccupancy(String id) =>
      throw UnimplementedError();
  @override
  Future<OccupancyEntity> createOccupancy({
    String? buildingId,
    required String roomId,
    required String startDate,
    required int durationMonths,
    String? primaryUserId,
  }) => throw UnimplementedError();
  @override
  Future<OccupancyDashboardData> getDashboard() async =>
      const OccupancyDashboardData(
        summary: OccupancyDashboardSummary(
          totalRooms: 1,
          occupiedRooms: 0,
          reservedRooms: 1,
          availableRooms: 0,
          underMaintenanceRooms: 0,
          occupancyRate: 0,
        ),
        units: [],
      );
  @override
  Future<List<OccupancyEntity>> getMyOccupancies() async => const [
    OccupancyEntity(
      id: 'occ-1',
      buildingId: 'b1',
      roomId: 'r1',
      primaryUserId: 'u1',
      startDate: '2026-12-01',
      endDate: '2027-03-01',
      status: 'reserved',
      agreedPrice: '1500000.00',
      roomNumber: 'A101',
      roomTypeName: 'Deluxe AC',
      residentName: 'Budi Penghuni',
    ),
  ];
  @override
  Future<List<OccupancyEntity>> getOccupancies({String? status}) async =>
      getMyOccupancies();
  @override
  Future<OccupancyEntity> rejectOccupancy(String id) =>
      throw UnimplementedError();
}

class _FakeRbacRepo implements RbacRepository {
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
  }) => throw UnimplementedError();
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
  }) async => const RbacRole(
    id: 'r1',
    name: 'security_guard',
    displayName: 'Petugas Keamanan',
    isSystem: false,
  );
  @override
  Future<List<PermissionItem>> getPermissions() async => const [
    PermissionItem(id: 'p1', name: 'room:read', module: 'room'),
  ];
  @override
  Future<List<RbacRole>> getRoles() async => const [
    RbacRole(
      id: 'r1',
      name: 'security_guard',
      displayName: 'Petugas Keamanan',
      isSystem: false,
    ),
  ];
  @override
  Future<List<ManagedUser>> getUsers() async => const [
    ManagedUser(
      id: 'u1',
      name: 'Pemilik Kost',
      email: 'owner@kost.local',
      isActive: true,
    ),
  ];
  @override
  Future<void> updateProfile(Map<String, dynamic> payload) async {}
}

void main() {
  late _FakeAuthRepo authRepo;
  late _FakeBuildingRepo buildingRepo;
  late _FakeRoomRepo roomRepo;
  late _FakeLeaseRepo leaseRepo;
  late _FakeRbacRepo rbacRepo;
  late AuthBloc authBloc;
  late BuildingContextCubit buildingCtxCubit;

  setUp(() async {
    await sl.reset();
    authRepo = _FakeAuthRepo();
    buildingRepo = _FakeBuildingRepo();
    roomRepo = _FakeRoomRepo();
    leaseRepo = _FakeLeaseRepo();
    rbacRepo = _FakeRbacRepo();

    authBloc = AuthBloc(
      getCurrentUser: GetCurrentUserUseCase(authRepo),
      startOidcLogin: StartOidcLoginUseCase(authRepo),
      handleOidcCallback: HandleOidcCallbackUseCase(authRepo),
      logout: LogoutUseCase(authRepo),
    );
    buildingCtxCubit = BuildingContextCubit(
      getBuildings: GetBuildingsUseCase(buildingRepo),
      createBuilding: CreateBuildingUseCase(buildingRepo),
      tokenStorage: InMemoryTokenStorage(),
    );

    authBloc.add(const AuthSessionChecked());
    await buildingCtxCubit.loadBuildings();

    sl.registerFactory(
      () => BuildingSettingsCubit(
        getSettings: GetBuildingSettingsUseCase(buildingRepo),
        updateSettings: UpdateBuildingSettingsUseCase(buildingRepo),
      ),
    );
    sl.registerLazySingleton(() => GetRoomTypesUseCase(roomRepo));
    sl.registerLazySingleton(() => GetRoomDetailUseCase(roomRepo));
    sl.registerLazySingleton(() => CreateRoomUseCase(roomRepo));
    sl.registerLazySingleton(() => UpdateRoomUseCase(roomRepo));
    sl.registerLazySingleton(() => UploadRoomImageUseCase(roomRepo));
    sl.registerLazySingleton(() => DeleteRoomImageUseCase(roomRepo));
    sl.registerLazySingleton(() => DeleteRoomUseCase(roomRepo));
    sl.registerFactory(
      () => RoomCubit(
        getRoomTypes: sl<GetRoomTypesUseCase>(),
        createRoomType: CreateRoomTypeUseCase(roomRepo),
        getRooms: GetRoomsUseCase(roomRepo),
        createRoom: sl<CreateRoomUseCase>(),
        updateRoomStatus: UpdateRoomStatusUseCase(roomRepo),
        updateRoomType: UpdateRoomTypeUseCase(roomRepo),
        deleteRoomType: DeleteRoomTypeUseCase(roomRepo),
        batchCreateRooms: BatchCreateRoomsUseCase(roomRepo),
        deleteRoom: sl<DeleteRoomUseCase>(),
        getBuildingCatalog: GetBuildingCatalogUseCase(buildingRepo),
        getRoomCatalog: GetRoomCatalogUseCase(roomRepo),
      ),
    );
    sl.registerFactory(
      () => RoomDetailCubit(
        getRoomDetail: sl<GetRoomDetailUseCase>(),
        updateRoomStatus: UpdateRoomStatusUseCase(roomRepo),
        uploadRoomImage: sl<UploadRoomImageUseCase>(),
        deleteRoomImage: sl<DeleteRoomImageUseCase>(),
        deleteRoom: sl<DeleteRoomUseCase>(),
        createOccupancy: CreateOccupancyUseCase(leaseRepo),
        getBuildingCatalog: GetBuildingCatalogUseCase(buildingRepo),
        getRbacOverview: GetRbacOverviewUseCase(rbacRepo),
      ),
    );
    sl.registerFactory(
      () => DashboardCubit(
        getDashboard: GetOccupancyDashboardUseCase(leaseRepo),
        getMyOccupancies: GetMyOccupanciesUseCase(leaseRepo),
      ),
    );
    sl.registerFactory(
      () => OccupancyCubit(
        getOccupancies: GetOccupanciesUseCase(leaseRepo),
        transitionOccupancy: TransitionOccupancyUseCase(leaseRepo),
        getMyOccupancies: GetMyOccupanciesUseCase(leaseRepo),
        createOccupancy: CreateOccupancyUseCase(leaseRepo),
        getRooms: GetRoomsUseCase(roomRepo),
        getRbacOverview: GetRbacOverviewUseCase(rbacRepo),
      ),
    );
    sl.registerFactory(
      () => RbacCubit(
        getOverview: GetRbacOverviewUseCase(rbacRepo),
        createRole: CreateCustomRoleUseCase(rbacRepo),
        deleteRole: DeleteCustomRoleUseCase(rbacRepo),
        assignRole: AssignUserRoleUseCase(rbacRepo),
        createStaff: CreateStaffUseCase(rbacRepo),
        updateRolePermissions: UpdateRolePermissionsUseCase(rbacRepo),
      ),
    );
    sl.registerFactory(() => ProfileCubit(UpdateProfileUseCase(rbacRepo)));
  });

  tearDown(() async {
    await authBloc.close();
    await buildingCtxCubit.close();
    await sl.reset();
  });

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: authBloc),
            BlocProvider.value(value: buildingCtxCubit),
          ],
          child: page,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('BuildingsPage menampilkan daftar gedung & 6 saklar modul', (
    tester,
  ) async {
    await pumpPage(tester, const BuildingsPage());
    expect(find.text('GDG-A · Kost Melati Utama'), findsOneWidget);
    expect(find.text('1. Aturan Pemesanan & Uang Muka'), findsOneWidget);
    expect(find.text('2. Aturan Pembatalan & Refund'), findsOneWidget);
    expect(find.text('Pesan Mandiri + Persetujuan Staf'), findsOneWidget);
    expect(find.text('O1 Finance & Billing'), findsOneWidget);
    expect(find.text('O6 AI / MCP Assistant'), findsOneWidget);
  });

  testWidgets(
    'RoomsPage mode Staf menampilkan tab Daftar Kamar, Tipe Kamar, dan Batch Generator',
    (tester) async {
      await pumpPage(tester, const RoomsPage());
      expect(find.text('Manajemen Kamar'), findsOneWidget);
      expect(find.text('+ Tambah Kamar'), findsOneWidget);
      expect(find.text('Batch Generator'), findsOneWidget);
      expect(find.text('Kamar A101'), findsOneWidget);
      expect(find.text('Tipe Kamar (1)'), findsOneWidget);

      await tester.tap(find.text('Tipe Kamar (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Deluxe AC'), findsOneWidget);
    },
  );

  testWidgets(
    'RoomsPage mode Penghuni menampilkan katalog terpadu tanpa tombol kelola tulis',
    (tester) async {
      authRepo.current = const AuthUser(
        id: 'u2',
        keycloakSub: 'sub2',
        email: 'resident@kost.local',
        name: 'Budi Penghuni',
        isOwner: false,
        roles: [UserRoleSummary(roleName: 'resident')],
        accessibleBuildingIds: [],
        permissions: [],
      );
      buildingRepo.returnEmptyBuildings = true;
      await tester.runAsync(() async {
        final done = authBloc.stream.firstWhere((s) => s.user?.id == 'u2');
        authBloc.add(const AuthSessionChecked());
        await done;
        await buildingCtxCubit.loadBuildings();
      });

      await pumpPage(tester, const RoomsPage());
      expect(find.text('Katalog & Pilih Kamar'), findsOneWidget);
      expect(find.text('Lihat & Sewa'), findsOneWidget);
      expect(find.text('+ Tambah Kamar'), findsNothing);
      expect(find.text('Batch Generator'), findsNothing);
    },
  );

  testWidgets(
    'RoomDetailPage mode Penghuni menampilkan fasilitas & validasi minimal sewa',
    (tester) async {
      authRepo.current = const AuthUser(
        id: 'u2',
        keycloakSub: 'sub2',
        email: 'resident@kost.local',
        name: 'Budi Penghuni',
        isOwner: false,
        roles: [UserRoleSummary(roleName: 'resident')],
        accessibleBuildingIds: [],
        permissions: [],
      );
      await tester.runAsync(() async {
        final done = authBloc.stream.firstWhere((s) => s.user?.id == 'u2');
        authBloc.add(const AuthSessionChecked());
        await done;
      });

      await pumpPage(
        tester,
        const RoomDetailPage(roomId: 'r1', buildingId: 'b1'),
      );
      expect(find.text('Kamar A101 · Deluxe AC'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
      expect(find.text('Kembali'), findsNothing);
      expect(
        find.text('Persetujuan: Butuh Persetujuan Staf · Min. 3 bulan'),
        findsOneWidget,
      );
      expect(find.text('Kamar nyaman menghadap taman'), findsOneWidget);
      expect(find.text('Ajukan Sewa Kamar'), findsWidgets);
    },
  );

  testWidgets('RoomFormPage menampilkan form tambah unit & galeri foto', (
    tester,
  ) async {
    await pumpPage(tester, const RoomFormPage());
    expect(find.text('Tambah Unit Kamar'), findsOneWidget);
    expect(find.text('Galeri Foto Kamar'), findsOneWidget);
    expect(find.text('Simpan Kamar'), findsOneWidget);
  });

  testWidgets(
    'OccupanciesPage menampilkan nomor kamar, nama penghuni, dan aksi Check-in',
    (tester) async {
      await pumpPage(tester, const OccupanciesPage());
      expect(find.text('Kamar A101 · Deluxe AC'), findsOneWidget);
      expect(
        find.text('Budi Penghuni · 2026-12-01 → 2027-03-01'),
        findsOneWidget,
      );
      expect(find.text('Check-in'), findsOneWidget);
      expect(find.text('+ Alokasi Manual'), findsOneWidget);
    },
  );

  testWidgets('RbacPage menampilkan role kustom dan tombol Simpan Izin', (
    tester,
  ) async {
    await pumpPage(tester, const RbacPage());
    expect(find.text('Petugas Keamanan (security_guard)'), findsOneWidget);
    expect(find.text('Buat Role Kustom'), findsOneWidget);
    expect(find.text('Simpan Izin'), findsOneWidget);
  });

  testWidgets('ProfilePage menampilkan form biodata dan tombol simpan', (
    tester,
  ) async {
    await pumpPage(tester, const ProfilePage());
    expect(find.text('Simpan Profil'), findsOneWidget);
    expect(find.text('Pemilik Kost'), findsWidgets);
  });

  testWidgets(
    'AppLayoutPage mempertahankan KostSidebarPanel saat navigasi nested AutoRouter',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final router = AppRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: authBloc),
            BlocProvider.value(value: buildingCtxCubit),
          ],
          child: MaterialApp.router(routerConfig: router.config()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      final sidebarFinder = find.byType(KostSidebarPanel);
      expect(sidebarFinder, findsOneWidget);
      final initialSidebarState = tester.element(sidebarFinder);

      expect(find.text('Pantau Hunian'), findsWidgets);
      expect(find.text('Kamar'), findsOneWidget);
      expect(find.text('Katalog & Pesan Kamar'), findsNothing);

      await tester.tap(find.text('Kamar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Manajemen Kamar'), findsOneWidget);
      expect(tester.element(sidebarFinder), equals(initialSidebarState));
    },
  );

  testWidgets('AppEmptyState menampilkan pesan dan tombol Coba Lagi', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppEmptyState(
            message: 'Data kosong',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );
    expect(find.text('Data kosong'), findsOneWidget);
    await tester.tap(find.text('Coba Lagi'));
    expect(retried, isTrue);
  });
}
