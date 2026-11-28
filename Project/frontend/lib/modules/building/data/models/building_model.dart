import '../../domain/entities/building.dart';

class BuildingModel {
  const BuildingModel._();

  static BuildingEntity entityFromJson(Map<String, dynamic> json) {
    return BuildingEntity(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      totalRooms: (json['totalRooms'] as num?)?.toInt() ?? 0,
    );
  }

  static BuildingSettingsEntity settingsFromJson(Map<String, dynamic> json) {
    return BuildingSettingsEntity(
      id: json['id']?.toString() ?? '',
      bookingPolicy:
          json['bookingPolicy']?.toString() ?? 'SELF_SERVICE_APPROVAL',
      minRentalMonths: (json['minRentalMonths'] as num?)?.toInt() ?? 1,
      bookingFeeMode: json['bookingFeeMode']?.toString() ?? 'FULL_MONTH',
      dpAmount: json['dpAmount']?.toString() ?? '0.00',
      dpExpiryHours: (json['dpExpiryHours'] as num?)?.toInt() ?? 24,
      settlementLeadDays: (json['settlementLeadDays'] as num?)?.toInt() ?? 3,
      cancellationGraceDays:
          (json['cancellationGraceDays'] as num?)?.toInt() ?? 14,
      cancellationFeeType:
          json['cancellationFeeType']?.toString() ?? 'PERCENTAGE',
      cancellationFeeValue: json['cancellationFeeValue']?.toString() ?? '0.00',
      lateCancellationPolicy:
          json['lateCancellationPolicy']?.toString() ?? 'FORFEIT',
      isFinanceActive: json['isFinanceActive'] == true,
      isMaintenanceActive: json['isMaintenanceActive'] == true,
      isGuestActive: json['isGuestActive'] == true,
      isInventoryActive: json['isInventoryActive'] == true,
      isNotificationActive: json['isNotificationActive'] == true,
      isAiActive: json['isAiActive'] == true,
      curfewTime: json['curfewTime']?.toString(),
      fineDailyRate: json['fineDailyRate']?.toString() ?? '0.00',
      autoInvoiceLeadDays: (json['autoInvoiceLeadDays'] as num?)?.toInt() ?? 7,
    );
  }

  static Map<String, dynamic> settingsToPayload(BuildingSettingsEntity s) {
    return {
      'bookingPolicy': s.bookingPolicy,
      'minRentalMonths': s.minRentalMonths,
      'bookingFeeMode': s.bookingFeeMode,
      'dpAmount': s.dpAmount,
      'dpExpiryHours': s.dpExpiryHours,
      'settlementLeadDays': s.settlementLeadDays,
      'cancellationGraceDays': s.cancellationGraceDays,
      'cancellationFeeType': s.cancellationFeeType,
      'cancellationFeeValue': s.cancellationFeeValue,
      'lateCancellationPolicy': s.lateCancellationPolicy,
      'isFinanceActive': s.isFinanceActive,
      'isMaintenanceActive': s.isMaintenanceActive,
      'isGuestActive': s.isGuestActive,
      'isInventoryActive': s.isInventoryActive,
      'isNotificationActive': s.isNotificationActive,
      'isAiActive': s.isAiActive,
      'fineDailyRate': s.fineDailyRate,
      'autoInvoiceLeadDays': s.autoInvoiceLeadDays,
    };
  }

  static BuildingCatalogItem catalogFromJson(Map<String, dynamic> json) {
    final rawPolicy = json['policy'];
    return BuildingCatalogItem(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      totalRooms: (json['totalRooms'] as num?)?.toInt() ?? 0,
      policy: rawPolicy is Map<String, dynamic>
          ? BuildingPolicyBrief(
              bookingPolicy:
                  rawPolicy['bookingPolicy']?.toString() ??
                  'SELF_SERVICE_APPROVAL',
              minRentalMonths:
                  (rawPolicy['minRentalMonths'] as num?)?.toInt() ?? 1,
              bookingFeeMode:
                  rawPolicy['bookingFeeMode']?.toString() ?? 'FULL_MONTH',
              dpAmount: rawPolicy['dpAmount']?.toString() ?? '0.00',
              isFinanceActive: rawPolicy['isFinanceActive'] == true,
            )
          : null,
    );
  }
}
