import { ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsBoolean,
  IsEnum,
  IsInt,
  IsNumberString,
  IsOptional,
  Matches,
  Min,
} from 'class-validator';
import {
  BookingFeeMode,
  BookingPolicy,
  CancellationFeeType,
  LateCancellationPolicy,
} from '../entities/building-setting.entity';

export class UpdateBuildingSettingsDto {
  @ApiPropertyOptional({ enum: BookingPolicy })
  @IsOptional()
  @IsEnum(BookingPolicy)
  bookingPolicy?: BookingPolicy;

  @ApiPropertyOptional({ minimum: 1 })
  @IsOptional()
  @IsInt()
  @Min(1)
  minRentalMonths?: number;

  @ApiPropertyOptional({ enum: BookingFeeMode })
  @IsOptional()
  @IsEnum(BookingFeeMode)
  bookingFeeMode?: BookingFeeMode;

  @ApiPropertyOptional({ example: '250000.00' })
  @IsOptional()
  @IsNumberString()
  dpAmount?: string;

  @ApiPropertyOptional({ minimum: 1 })
  @IsOptional()
  @IsInt()
  @Min(1)
  dpExpiryHours?: number;

  @ApiPropertyOptional({ minimum: 0 })
  @IsOptional()
  @IsInt()
  @Min(0)
  settlementLeadDays?: number;

  @ApiPropertyOptional({ minimum: 0 })
  @IsOptional()
  @IsInt()
  @Min(0)
  cancellationGraceDays?: number;

  @ApiPropertyOptional({ enum: CancellationFeeType })
  @IsOptional()
  @IsEnum(CancellationFeeType)
  cancellationFeeType?: CancellationFeeType;

  @ApiPropertyOptional({ example: '10.00' })
  @IsOptional()
  @IsNumberString()
  cancellationFeeValue?: string;

  @ApiPropertyOptional({ enum: LateCancellationPolicy })
  @IsOptional()
  @IsEnum(LateCancellationPolicy)
  lateCancellationPolicy?: LateCancellationPolicy;

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  isFinanceActive?: boolean;

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  isMaintenanceActive?: boolean;

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  isGuestActive?: boolean;

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  isInventoryActive?: boolean;

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  isNotificationActive?: boolean;

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  isAiActive?: boolean;

  @ApiPropertyOptional({ nullable: true, example: '22:00:00' })
  @IsOptional()
  @Matches(/^\d{2}:\d{2}(:\d{2})?$/, {
    message: 'Format curfewTime harus HH:mm atau HH:mm:ss',
  })
  curfewTime?: string | null;

  @ApiPropertyOptional({ example: '25000.00' })
  @IsOptional()
  @IsNumberString()
  fineDailyRate?: string;

  @ApiPropertyOptional({ minimum: 0 })
  @IsOptional()
  @IsInt()
  @Min(0)
  autoInvoiceLeadDays?: number;
}
