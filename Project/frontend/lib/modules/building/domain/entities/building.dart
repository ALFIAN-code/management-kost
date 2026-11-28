import 'package:equatable/equatable.dart';

class BuildingEntity extends Equatable {
  const BuildingEntity({
    required this.id,
    required this.code,
    required this.name,
    required this.address,
    required this.totalRooms,
  });

  final String id;
  final String code;
  final String name;
  final String address;
  final int totalRooms;

  @override
  List<Object?> get props => [id, code, name, address, totalRooms];
}

class BuildingSettingsEntity extends Equatable {
  const BuildingSettingsEntity({
    required this.id,
    required this.bookingPolicy,
    required this.minRentalMonths,
    required this.bookingFeeMode,
    required this.dpAmount,
    required this.dpExpiryHours,
    required this.settlementLeadDays,
    required this.cancellationGraceDays,
    required this.cancellationFeeType,
    required this.cancellationFeeValue,
    required this.lateCancellationPolicy,
    required this.isFinanceActive,
    required this.isMaintenanceActive,
    required this.isGuestActive,
    required this.isInventoryActive,
    required this.isNotificationActive,
    required this.isAiActive,
    required this.fineDailyRate,
    required this.autoInvoiceLeadDays,
    this.curfewTime,
  });

  final String id;
  final String bookingPolicy;
  final int minRentalMonths;
  final String bookingFeeMode;
  final String dpAmount;
  final int dpExpiryHours;
  final int settlementLeadDays;
  final int cancellationGraceDays;
  final String cancellationFeeType;
  final String cancellationFeeValue;
  final String lateCancellationPolicy;
  final bool isFinanceActive;
  final bool isMaintenanceActive;
  final bool isGuestActive;
  final bool isInventoryActive;
  final bool isNotificationActive;
  final bool isAiActive;
  final String? curfewTime;
  final String fineDailyRate;
  final int autoInvoiceLeadDays;

  BuildingSettingsEntity copyWith({
    String? bookingPolicy,
    int? minRentalMonths,
    String? bookingFeeMode,
    String? dpAmount,
    int? dpExpiryHours,
    int? settlementLeadDays,
    int? cancellationGraceDays,
    String? cancellationFeeType,
    String? cancellationFeeValue,
    String? lateCancellationPolicy,
    bool? isFinanceActive,
    bool? isMaintenanceActive,
    bool? isGuestActive,
    bool? isInventoryActive,
    bool? isNotificationActive,
    bool? isAiActive,
    String? curfewTime,
    String? fineDailyRate,
    int? autoInvoiceLeadDays,
  }) {
    return BuildingSettingsEntity(
      id: id,
      bookingPolicy: bookingPolicy ?? this.bookingPolicy,
      minRentalMonths: minRentalMonths ?? this.minRentalMonths,
      bookingFeeMode: bookingFeeMode ?? this.bookingFeeMode,
      dpAmount: dpAmount ?? this.dpAmount,
      dpExpiryHours: dpExpiryHours ?? this.dpExpiryHours,
      settlementLeadDays: settlementLeadDays ?? this.settlementLeadDays,
      cancellationGraceDays:
          cancellationGraceDays ?? this.cancellationGraceDays,
      cancellationFeeType: cancellationFeeType ?? this.cancellationFeeType,
      cancellationFeeValue: cancellationFeeValue ?? this.cancellationFeeValue,
      lateCancellationPolicy:
          lateCancellationPolicy ?? this.lateCancellationPolicy,
      isFinanceActive: isFinanceActive ?? this.isFinanceActive,
      isMaintenanceActive: isMaintenanceActive ?? this.isMaintenanceActive,
      isGuestActive: isGuestActive ?? this.isGuestActive,
      isInventoryActive: isInventoryActive ?? this.isInventoryActive,
      isNotificationActive: isNotificationActive ?? this.isNotificationActive,
      isAiActive: isAiActive ?? this.isAiActive,
      curfewTime: curfewTime ?? this.curfewTime,
      fineDailyRate: fineDailyRate ?? this.fineDailyRate,
      autoInvoiceLeadDays: autoInvoiceLeadDays ?? this.autoInvoiceLeadDays,
    );
  }

  @override
  List<Object?> get props => [
    id,
    bookingPolicy,
    minRentalMonths,
    bookingFeeMode,
    dpAmount,
    dpExpiryHours,
    settlementLeadDays,
    cancellationGraceDays,
    cancellationFeeType,
    cancellationFeeValue,
    lateCancellationPolicy,
    isFinanceActive,
    isMaintenanceActive,
    isGuestActive,
    isInventoryActive,
    isNotificationActive,
    isAiActive,
    curfewTime,
    fineDailyRate,
    autoInvoiceLeadDays,
  ];
}

class BuildingPolicyBrief extends Equatable {
  const BuildingPolicyBrief({
    required this.bookingPolicy,
    required this.minRentalMonths,
    required this.bookingFeeMode,
    required this.dpAmount,
    required this.isFinanceActive,
  });

  final String bookingPolicy;
  final int minRentalMonths;
  final String bookingFeeMode;
  final String dpAmount;
  final bool isFinanceActive;

  @override
  List<Object?> get props => [
    bookingPolicy,
    minRentalMonths,
    bookingFeeMode,
    dpAmount,
    isFinanceActive,
  ];
}

class BuildingCatalogItem extends Equatable {
  const BuildingCatalogItem({
    required this.id,
    required this.code,
    required this.name,
    required this.address,
    required this.totalRooms,
    this.policy,
  });

  final String id;
  final String code;
  final String name;
  final String address;
  final int totalRooms;
  final BuildingPolicyBrief? policy;

  @override
  List<Object?> get props => [id, code, name, address, totalRooms, policy];
}
