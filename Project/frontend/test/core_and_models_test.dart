import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kost_management_web/core/network/api_response.dart';
import 'package:kost_management_web/core/network/dio_error_parser.dart';
import 'package:kost_management_web/modules/auth/data/models/auth_user_model.dart';
import 'package:kost_management_web/modules/auth/domain/entities/auth_user.dart';
import 'package:kost_management_web/modules/building/data/models/building_model.dart';
import 'package:kost_management_web/modules/lease/data/models/occupancy_model.dart';
import 'package:kost_management_web/modules/room/data/models/room_model.dart';

void main() {
  group('extractServerErrorMessage & ApiResponse', () {
    test('mengekstrak pesan dan errors field 422 dari DioException', () {
      final err = DioException(
        requestOptions: RequestOptions(path: '/occupancies'),
        response: Response(
          requestOptions: RequestOptions(path: '/occupancies'),
          statusCode: 422,
          data: {
            'status': false,
            'message': 'Validasi gagal',
            'errors': {
              'durationMonths': ['Minimal sewa 3 bulan'],
            },
          },
        ),
      );

      expect(
        extractServerErrorMessage(err),
        'Validasi gagal: Minimal sewa 3 bulan',
      );
    });

    test('mem-parsing ApiResponse lengkap dengan PaginationMeta', () {
      final parsed = ApiResponse<List<String>>.fromJson({
        'status': true,
        'message': 'OK',
        'data': ['A101', 'A102'],
        'meta': {'page': 2, 'limit': 10, 'total': 25, 'totalPages': 3},
      }, (raw) => (raw as List<dynamic>).map((e) => e.toString()).toList());

      expect(parsed.status, isTrue);
      expect(parsed.data, ['A101', 'A102']);
      expect(parsed.meta?.page, 2);
      expect(parsed.meta?.totalPages, 3);
    });
  });

  group('Data Models & Domain Helpers', () {
    test('AuthUserModel & hasPermission bekerja untuk owner dan admin', () {
      final ownerModel = AuthUserModel.fromJson({
        'id': 'u1',
        'keycloakSub': 'sub1',
        'email': 'owner@kost.local',
        'name': 'Owner',
        'isOwner': true,
        'roles': [
          {'roleName': 'owner', 'buildingId': null},
        ],
        'accessibleBuildingIds': <String>[],
        'permissions': ['*'],
      }).toEntity();

      expect(ownerModel.hasPermission('anything:write'), isTrue);
      expect(ownerModel.primaryRoleLabel, 'Pemilik Kost');

      const adminUser = AuthUser(
        id: 'u2',
        keycloakSub: 'sub2',
        email: 'admin@kost.local',
        name: 'Admin',
        isOwner: false,
        roles: [UserRoleSummary(roleName: 'admin', buildingId: 'b1')],
        accessibleBuildingIds: ['b1'],
        permissions: ['room:read', 'room:write'],
      );
      expect(adminUser.hasPermission('room:read'), isTrue);
      expect(adminUser.hasPermission('building:write'), isFalse);
    });

    test('BuildingModel mem-parsing gedung, settings, dan catalog', () {
      final b = BuildingModel.entityFromJson({
        'id': 'b1',
        'code': 'GDG-A',
        'name': 'Kost Melati',
        'address': 'Jl. Mawar',
        'totalRooms': 10,
      });
      expect(b.code, 'GDG-A');
      expect(b.totalRooms, 10);

      final s = BuildingModel.settingsFromJson({
        'id': 's1',
        'bookingPolicy': 'SELF_SERVICE_APPROVAL',
        'minRentalMonths': 3,
        'bookingFeeMode': 'FIXED_DP',
        'dpAmount': '250000.00',
        'isFinanceActive': false,
        'isAiActive': true,
      });
      expect(s.minRentalMonths, 3);
      expect(s.isFinanceActive, isFalse);
      expect(BuildingModel.settingsToPayload(s)['bookingFeeMode'], 'FIXED_DP');
    });

    test(
      'RoomModel & OccupancyModel mem-parsing entitas kamar dan dashboard',
      () {
        final room = RoomModel.roomFromJson({
          'id': 'r1',
          'buildingId': 'b1',
          'roomNumber': 'A101',
          'floor': 1,
          'capacity': 2,
          'physicalStatus': 'available',
          'basePrice': '1500000.00',
          'roomType': {'id': 'rt1', 'name': 'Deluxe AC'},
        });
        expect(room.roomTypeName, 'Deluxe AC');
        expect(room.capacity, 2);

        final dashboard = OccupancyModel.dashboardFromJson({
          'summary': {
            'totalRooms': 4,
            'occupiedRooms': 2,
            'reservedRooms': 1,
            'availableRooms': 1,
            'underMaintenanceRooms': 0,
            'occupancyRate': 50.0,
          },
          'units': [
            {
              'id': 'r1',
              'roomNumber': 'A101',
              'floor': 1,
              'capacity': 1,
              'physicalStatus': 'available',
              'basePrice': '1500000.00',
              'roomTypeName': 'Deluxe AC',
              'occupancyState': 'occupied',
              'activeSlots': 1,
              'occupants': [
                {
                  'occupancyId': 'o1',
                  'status': 'active',
                  'startDate': '2026-12-01',
                  'endDate': '2027-01-01',
                  'resident': {'name': 'Budi', 'email': 'budi@kost.local'},
                },
              ],
            },
          ],
        });
        expect(dashboard.summary.occupancyRate, 50.0);
        expect(dashboard.units.first.occupants.first.residentName, 'Budi');
      },
    );
  });
}
