import { Entity, Enum, OneToOne, Opt, Property } from '@mikro-orm/core';
import { BaseTimestampEntity } from '../../../common/entities/base-timestamp.entity';
import { BuildingEntity } from './building.entity';

export enum BookingPolicy {
  ADMIN_ASSIGN_ONLY = 'ADMIN_ASSIGN_ONLY',
  SELF_SERVICE_APPROVAL = 'SELF_SERVICE_APPROVAL',
  SELF_SERVICE_INSTANT = 'SELF_SERVICE_INSTANT',
}

export enum BookingFeeMode {
  FULL_MONTH = 'FULL_MONTH',
  FIXED_DP = 'FIXED_DP',
  NO_DP = 'NO_DP',
}

export enum CancellationFeeType {
  NONE = 'NONE',
  PERCENTAGE = 'PERCENTAGE',
  FIXED = 'FIXED',
}

export enum LateCancellationPolicy {
  FORFEIT = 'FORFEIT',
  MANUAL_OVERRIDE = 'MANUAL_OVERRIDE',
}

@Entity({ tableName: 'building_settings' })
export class BuildingSettingEntity extends BaseTimestampEntity {
  @OneToOne(() => BuildingEntity, {
    owner: true,
    fieldName: 'building_id',
    deleteRule: 'cascade',
  })
  building!: BuildingEntity;

  @Enum({
    items: () => BookingPolicy,
    default: BookingPolicy.SELF_SERVICE_APPROVAL,
    fieldName: 'booking_policy',
  })
  bookingPolicy: BookingPolicy & Opt = BookingPolicy.SELF_SERVICE_APPROVAL;

  @Property({ type: 'int', default: 1, fieldName: 'min_rental_months' })
  minRentalMonths: number & Opt = 1;

  @Enum({
    items: () => BookingFeeMode,
    default: BookingFeeMode.FULL_MONTH,
    fieldName: 'booking_fee_mode',
  })
  bookingFeeMode: BookingFeeMode & Opt = BookingFeeMode.FULL_MONTH;

  @Property({
    type: 'numeric',
    precision: 14,
    scale: 2,
    default: '0.00',
    fieldName: 'dp_amount',
  })
  dpAmount: string & Opt = '0.00';

  @Property({ type: 'int', default: 24, fieldName: 'dp_expiry_hours' })
  dpExpiryHours: number & Opt = 24;

  @Property({ type: 'int', default: 3, fieldName: 'settlement_lead_days' })
  settlementLeadDays: number & Opt = 3;

  @Property({ type: 'int', default: 14, fieldName: 'cancellation_grace_days' })
  cancellationGraceDays: number & Opt = 14;

  @Enum({
    items: () => CancellationFeeType,
    default: CancellationFeeType.PERCENTAGE,
    fieldName: 'cancellation_fee_type',
  })
  cancellationFeeType: CancellationFeeType & Opt =
    CancellationFeeType.PERCENTAGE;

  @Property({
    type: 'numeric',
    precision: 14,
    scale: 2,
    default: '0.00',
    fieldName: 'cancellation_fee_value',
  })
  cancellationFeeValue: string & Opt = '0.00';

  @Enum({
    items: () => LateCancellationPolicy,
    default: LateCancellationPolicy.FORFEIT,
    fieldName: 'late_cancellation_policy',
  })
  lateCancellationPolicy: LateCancellationPolicy & Opt =
    LateCancellationPolicy.FORFEIT;

  @Property({ type: 'boolean', default: true, fieldName: 'is_finance_active' })
  isFinanceActive: boolean & Opt = true;

  @Property({
    type: 'boolean',
    default: true,
    fieldName: 'is_maintenance_active',
  })
  isMaintenanceActive: boolean & Opt = true;

  @Property({ type: 'boolean', default: true, fieldName: 'is_guest_active' })
  isGuestActive: boolean & Opt = true;

  @Property({
    type: 'boolean',
    default: true,
    fieldName: 'is_inventory_active',
  })
  isInventoryActive: boolean & Opt = true;

  @Property({
    type: 'boolean',
    default: true,
    fieldName: 'is_notification_active',
  })
  isNotificationActive: boolean & Opt = true;

  @Property({ type: 'boolean', default: true, fieldName: 'is_ai_active' })
  isAiActive: boolean & Opt = true;

  @Property({ type: 'time', nullable: true, fieldName: 'curfew_time' })
  curfewTime?: string | null;

  @Property({
    type: 'numeric',
    precision: 14,
    scale: 2,
    default: '0.00',
    fieldName: 'fine_daily_rate',
  })
  fineDailyRate: string & Opt = '0.00';

  @Property({
    type: 'int',
    default: 7,
    fieldName: 'auto_invoice_lead_days',
  })
  autoInvoiceLeadDays: number & Opt = 7;
}
