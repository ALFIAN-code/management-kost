import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kost_management_web/core/network/token_storage.dart';
import 'package:kost_management_web/core/theme/app_theme.dart';
import 'package:kost_management_web/core/theme/ui_preferences.dart';
import 'package:kost_management_web/modules/auth/domain/entities/auth_user.dart';
import 'package:kost_management_web/modules/auth/domain/repositories/auth_repository.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/handle_oidc_callback_usecase.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/logout_usecase.dart';
import 'package:kost_management_web/modules/auth/domain/usecases/start_oidc_login_usecase.dart';
import 'package:kost_management_web/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:kost_management_web/modules/building/domain/entities/building.dart';
import 'package:kost_management_web/modules/building/domain/repositories/building_repository.dart';
import 'package:kost_management_web/modules/building/domain/usecases/create_building_usecase.dart';
import 'package:kost_management_web/modules/building/domain/usecases/get_buildings_usecase.dart';
import 'package:kost_management_web/modules/building/presentation/cubit/building_context_cubit.dart';
import 'package:kost_management_web/modules/lease/domain/entities/occupancy.dart';
import 'package:kost_management_web/modules/lease/domain/repositories/lease_repository.dart';
import 'package:kost_management_web/modules/lease/domain/usecases/get_my_occupancies_usecase.dart';
import 'package:kost_management_web/modules/lease/domain/usecases/get_occupancy_dashboard_usecase.dart';
import 'package:kost_management_web/modules/lease/presentation/cubit/dashboard_cubit.dart';
import 'package:kost_management_web/modules/lease/presentation/pages/dashboard_home_page.dart';
import 'package:kost_management_web/modules/shared/presentation/widgets/kost_board_card.dart';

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
  Future<BuildingEntity> updateBuilding({
    required String id,
    String? code,
    String? name,
    String? address,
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
  Future<List<BuildingCatalogItem>> getCatalog() async => const [];
  @override
  Future<BuildingSettingsEntity> getSettings(String buildingId) =>
      throw UnimplementedError();
  @override
  Future<BuildingSettingsEntity> updateSettings(
    String buildingId,
    Map<String, dynamic> payload,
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
          totalRooms: 2,
          occupiedRooms: 1,
          reservedRooms: 0,
          availableRooms: 1,
          underMaintenanceRooms: 0,
          occupancyRate: 50.0,
        ),
        units: [
          DashboardRoomUnit(
            id: 'r1',
            roomNumber: 'A101',
            floor: 1,
            capacity: 1,
            physicalStatus: 'available',
            basePrice: '1500000.00',
            roomTypeName: 'Deluxe AC',
            occupancyState: 'occupied',
            activeSlots: 1,
            occupants: [
              DashboardOccupant(
                occupancyId: 'occ-1',
                status: 'active',
                startDate: '2026-12-01',
                endDate: '2027-01-01',
                residentName: 'Penghuni Demo',
              ),
            ],
          ),
          DashboardRoomUnit(
            id: 'r2',
            roomNumber: 'A102',
            floor: 1,
            capacity: 1,
            physicalStatus: 'available',
            basePrice: '1500000.00',
            roomTypeName: 'Deluxe AC',
            occupancyState: 'available',
            activeSlots: 0,
          ),
        ],
      );
  @override
  Future<List<OccupancyEntity>> getMyOccupancies() async => const [];
  @override
  Future<List<OccupancyEntity>> getOccupancies({String? status}) async =>
      const [];
  @override
  Future<OccupancyEntity> rejectOccupancy(String id) =>
      throw UnimplementedError();
}

void main() {
  tearDown(() => UiPreferences.instance.resetForTest());

  test('UiPreferences toggles dark theme and sidebar rail state', () {
    final prefs = UiPreferences.instance;
    prefs.resetForTest();

    expect(prefs.isDarkMode, isFalse);
    expect(prefs.sidebarExpanded, isTrue);

    prefs.toggleTheme();
    prefs.toggleSidebar();

    expect(prefs.isDarkMode, isTrue);
    expect(prefs.sidebarExpanded, isFalse);
  });

  testWidgets('KostFilterPill renders count badge and handles tap', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: KostFilterPill(
            label: 'Dipesan',
            count: 3,
            selected: true,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Dipesan'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.text('Dipesan'));
    expect(tapped, isTrue);
  });

  testWidgets('DashboardHomeBody membuka modal detail saat unit kamar diklik', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final authBloc = AuthBloc(
      getCurrentUser: GetCurrentUserUseCase(_FakeAuthRepo()),
      startOidcLogin: StartOidcLoginUseCase(_FakeAuthRepo()),
      handleOidcCallback: HandleOidcCallbackUseCase(_FakeAuthRepo()),
      logout: LogoutUseCase(_FakeAuthRepo()),
    );
    final buildingCubit = BuildingContextCubit(
      getBuildings: GetBuildingsUseCase(_FakeBuildingRepo()),
      createBuilding: CreateBuildingUseCase(_FakeBuildingRepo()),
      tokenStorage: InMemoryTokenStorage(),
    );
    final dashboardCubit = DashboardCubit(
      getDashboard: GetOccupancyDashboardUseCase(_FakeLeaseRepo()),
      getMyOccupancies: GetMyOccupanciesUseCase(_FakeLeaseRepo()),
    );

    await buildingCubit.loadBuildings();
    await dashboardCubit.loadStaffDashboard();
    addTearDown(() async {
      await authBloc.close();
      await buildingCubit.close();
      await dashboardCubit.close();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: authBloc),
            BlocProvider.value(value: buildingCubit),
            BlocProvider.value(value: dashboardCubit),
          ],
          child: Scaffold(
            body: SingleChildScrollView(
              child: DashboardHomeBody(onRefresh: () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('A101'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Kamar A101 — Deluxe AC'), findsOneWidget);
    expect(find.text('Lihat Kontrak Sewa'), findsOneWidget);
  });
}
