import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kost_management_web/core/network/token_storage.dart';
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
import 'package:kost_management_web/modules/shared/presentation/widgets/app_stat_card.dart';
import 'package:kost_management_web/modules/shared/presentation/widgets/app_status_badge.dart';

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
      name: 'Kost Melati',
      address: 'Jl. Mawar',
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
  testWidgets('AppStatusBadge & AppStatCard render label yang tepat', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AppStatusBadge(status: 'reserved'),
              AppStatCard(
                label: 'Total Kamar',
                value: '12',
                icon: Icons.meeting_room_outlined,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Dipesan'), findsOneWidget);
    expect(find.text('Total Kamar'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
  });

  testWidgets('DashboardHomeBody menampilkan KPI & unit kamar gedung aktif', (
    tester,
  ) async {
    final authRepo = _FakeAuthRepo();
    final buildingRepo = _FakeBuildingRepo();
    final leaseRepo = _FakeLeaseRepo();

    final authBloc = AuthBloc(
      getCurrentUser: GetCurrentUserUseCase(authRepo),
      startOidcLogin: StartOidcLoginUseCase(authRepo),
      handleOidcCallback: HandleOidcCallbackUseCase(authRepo),
      logout: LogoutUseCase(authRepo),
    );
    final buildingCubit = BuildingContextCubit(
      getBuildings: GetBuildingsUseCase(buildingRepo),
      createBuilding: CreateBuildingUseCase(buildingRepo),
      tokenStorage: InMemoryTokenStorage(),
    );
    final dashboardCubit = DashboardCubit(
      getDashboard: GetOccupancyDashboardUseCase(leaseRepo),
      getMyOccupancies: GetMyOccupanciesUseCase(leaseRepo),
    );

    await buildingCubit.loadBuildings();
    await dashboardCubit.loadStaffDashboard();

    await tester.pumpWidget(
      MaterialApp(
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

    expect(find.text('Ringkasan Gedung Kost Melati'), findsOneWidget);
    expect(find.text('50.0%'), findsOneWidget);
    expect(find.text('A101'), findsOneWidget);
  });
}
