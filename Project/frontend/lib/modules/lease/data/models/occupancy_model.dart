import '../../domain/entities/occupancy.dart';

class OccupancyModel {
  const OccupancyModel._();

  static OccupancyEntity fromJson(Map<String, dynamic> json) {
    return OccupancyEntity(
      id: json['id']?.toString() ?? '',
      buildingId: json['buildingId']?.toString() ?? '',
      roomId: json['roomId']?.toString() ?? '',
      primaryUserId: json['primaryUserId']?.toString() ?? '',
      startDate: json['startDate']?.toString() ?? '',
      endDate: json['endDate']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      agreedPrice: json['agreedPrice']?.toString() ?? '0.00',
      roomNumber: json['roomNumber']?.toString(),
      roomTypeName: json['roomTypeName']?.toString(),
      residentName: json['residentName']?.toString(),
      residentEmail: json['residentEmail']?.toString(),
    );
  }

  static OccupancyDashboardData dashboardFromJson(Map<String, dynamic> json) {
    final s = json['summary'] as Map<String, dynamic>? ?? {};
    final rawUnits = json['units'] as List<dynamic>? ?? [];

    return OccupancyDashboardData(
      summary: OccupancyDashboardSummary(
        totalRooms: (s['totalRooms'] as num?)?.toInt() ?? 0,
        occupiedRooms: (s['occupiedRooms'] as num?)?.toInt() ?? 0,
        reservedRooms: (s['reservedRooms'] as num?)?.toInt() ?? 0,
        availableRooms: (s['availableRooms'] as num?)?.toInt() ?? 0,
        underMaintenanceRooms:
            (s['underMaintenanceRooms'] as num?)?.toInt() ?? 0,
        occupancyRate: (s['occupancyRate'] as num?)?.toDouble() ?? 0,
      ),
      units: rawUnits.whereType<Map<String, dynamic>>().map((u) {
        final rawOccs = u['occupants'] as List<dynamic>? ?? [];
        return DashboardRoomUnit(
          id: u['id']?.toString() ?? '',
          roomNumber: u['roomNumber']?.toString() ?? '',
          floor: (u['floor'] as num?)?.toInt() ?? 1,
          capacity: (u['capacity'] as num?)?.toInt() ?? 1,
          physicalStatus: u['physicalStatus']?.toString() ?? 'available',
          basePrice: u['basePrice']?.toString() ?? '0.00',
          roomTypeName: u['roomTypeName']?.toString() ?? '-',
          occupancyState: u['occupancyState']?.toString() ?? 'available',
          activeSlots: (u['activeSlots'] as num?)?.toInt() ?? 0,
          occupants: rawOccs.whereType<Map<String, dynamic>>().map((o) {
            final res = o['resident'] as Map<String, dynamic>?;
            return DashboardOccupant(
              occupancyId: o['occupancyId']?.toString() ?? '',
              status: o['status']?.toString() ?? '',
              startDate: o['startDate']?.toString() ?? '',
              endDate: o['endDate']?.toString() ?? '',
              residentName: res?['name']?.toString(),
              residentEmail: res?['email']?.toString(),
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}
