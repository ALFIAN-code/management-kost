import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kost_management_web/core/di/injection.dart';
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
import 'package:kost_management_web/modules/lease/presentation/cubit/catalog_booking_cubit.dart';
import 'package:kost_management_web/modules/lease/presentation/cubit/dashboard_cubit.dart';
import 'package:kost_management_web/modules/lease/presentation/cubit/occupancy_cubit.dart';
import 'package:kost_management_web/modules/lease/presentation/pages/catalog_booking_page.dart';
import 'package:kost_management_web/modules/lease/presentation/pages/occupancies_page.dart';
import 'package:kost_management_web/modules/room/domain/entities/room.dart';
import 'package:kost_management_web/modules/room/domain/repositories/room_repository.dart';
import 'package:kost_management_web/modules/room/domain/usecases/create_room_type_usecase.dart';
import 'package:kost_management_web/modules/room/domain/usecases/create_room_usecase.dart';
import 'package:kost_management_web/modules/room/domain/usecases/get_room_catalog_usecase.dart';
import 'package:kost_management_web/modules/room/domain/usecases/get_room_types_usecase.dart';
import 'package:kost_management_web/modules/room/domain/usecases/get_rooms_usecase.dart';
import 'package:kost_management_web/modules/room/domain/usecases/update_room_status_usecase.dart';
import 'package:kost_management_web/modules/room/presentation/cubit/room_cubit.dart';
import 'package:kost_management_web/modules/room/presentation/pages/rooms_page.dart';
import 'package:kost_management_web/modules/shared/presentation/widgets/app_empty_state.dart';

class _FakeAuthRepo implements AuthRepository {
  @override
  Future<AuthUser> handleOidcCallback(String code) =>
      throw UnimplementedError();
  @override
  Future<void> logout() async {}
  @override
  Future<AuthUser?> restoreSession() async => const AuthUser(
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
  Future<void> startOidcLogin() async {}
}

class _FakeBuildingRepo implements BuildingRepository {
  @override
  Future<BuildingEntity> createBuilding({
    required String code,
    required String name,
    required String address,
  }) => throw UnimplementedError();
  @override
  Future<List<BuildingEntity>> getBuildings() async => const [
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
  @override
  Future<RoomEntity> createRoom({
    required String roomTypeId,
    required String roomNumber,
    required int floor,
    required int capacity,
    required String basePrice,
    String? description,
  }) => throw UnimplementedError();
  @override
  Future<RoomTypeEntity> createRoomType({
    required String name,
    required List<String> facilities,
  }) => throw UnimplementedError();
  @override
  Future<List<RoomEntity>> getPublicCatalog(String buildingId) async =>
      getRooms();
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
    String? physicalStatus,
    String? query,
  }) async => const [
    RoomEntity(
      id: 'r1',
      buildingId: 'b1',
      roomNumber: 'A101',
      floor: 1,
      capacity: 1,
      physicalStatus: 'available',
      basePrice: '1500000.00',
      roomTypeName: 'Deluxe AC',
    ),
  ];
  @override
  Future<RoomEntity> updateRoomPhysicalStatus(
    String roomId,
    String physicalStatus,
  ) => throw UnimplementedError();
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
  late AuthBloc authBloc;
  late BuildingContextCubit buildingCtxCubit;

  setUp(() async {
    await sl.reset();
    final authRepo = _FakeAuthRepo();
    final buildingRepo = _FakeBuildingRepo();
    final roomRepo = _FakeRoomRepo();
    final leaseRepo = _FakeLeaseRepo();
    final rbacRepo = _FakeRbacRepo();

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
    sl.registerFactory(
      () => RoomCubit(
        getRoomTypes: GetRoomTypesUseCase(roomRepo),
        createRoomType: CreateRoomTypeUseCase(roomRepo),
        getRooms: GetRoomsUseCase(roomRepo),
        createRoom: CreateRoomUseCase(roomRepo),
        updateRoomStatus: UpdateRoomStatusUseCase(roomRepo),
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
      ),
    );
    sl.registerFactory(
      () => CatalogBookingCubit(
        getBuildingCatalog: GetBuildingCatalogUseCase(buildingRepo),
        getRoomCatalog: GetRoomCatalogUseCase(roomRepo),
        getMyOccupancies: GetMyOccupanciesUseCase(leaseRepo),
        createOccupancy: CreateOccupancyUseCase(leaseRepo),
        transitionOccupancy: TransitionOccupancyUseCase(leaseRepo),
      ),
    );
    sl.registerFactory(
      () => RbacCubit(
        getOverview: GetRbacOverviewUseCase(rbacRepo),
        createRole: CreateCustomRoleUseCase(rbacRepo),
        deleteRole: DeleteCustomRoleUseCase(rbacRepo),
        assignRole: AssignUserRoleUseCase(rbacRepo),
        createStaff: CreateStaffUseCase(rbacRepo),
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
    expect(find.text('O1 Finance & Billing'), findsOneWidget);
    expect(find.text('O6 AI / MCP Assistant'), findsOneWidget);
  });

  testWidgets('RoomsPage menampilkan tipe kamar, unit kamar, dan filter', (
    tester,
  ) async {
    await pumpPage(tester, const RoomsPage());
    expect(find.text('Kamar A101'), findsOneWidget);
    expect(find.text('Deluxe AC (AC, WiFi)'), findsOneWidget);
  });

  testWidgets('OccupanciesPage menampilkan kontrak sewa dan aksi Check-in', (
    tester,
  ) async {
    await pumpPage(tester, const OccupanciesPage());
    expect(find.text('Periode: 2026-12-01 → 2027-03-01'), findsOneWidget);
    expect(find.text('Check-in'), findsOneWidget);
  });

  testWidgets('CatalogBookingPage menampilkan katalog kamar dan kontrak saya', (
    tester,
  ) async {
    await pumpPage(tester, const CatalogBookingPage());
    expect(find.text('Kamar A101'), findsOneWidget);
    expect(find.text('Pengajuan & Kontrak Saya'), findsOneWidget);
  });

  testWidgets('RbacPage menampilkan role kustom dan daftar pengguna', (
    tester,
  ) async {
    await pumpPage(tester, const RbacPage());
    expect(find.text('Petugas Keamanan (security_guard)'), findsOneWidget);
    expect(find.text('Buat Role Kustom'), findsOneWidget);
  });

  testWidgets('ProfilePage menampilkan form biodata dan tombol simpan', (
    tester,
  ) async {
    await pumpPage(tester, const ProfilePage());
    expect(find.text('Simpan Profil'), findsOneWidget);
    expect(find.text('Pemilik Kost'), findsWidgets);
  });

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
