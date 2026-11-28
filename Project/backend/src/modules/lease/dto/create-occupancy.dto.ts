import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsDateString,
  IsInt,
  IsNumberString,
  IsOptional,
  IsUUID,
  Min,
} from 'class-validator';

export class CreateOccupancyDto {
  @ApiPropertyOptional({
    description: 'Opsional jika header X-Building-ID sudah dikirim',
  })
  @IsOptional()
  @IsUUID('4')
  buildingId?: string;

  @ApiProperty()
  @IsUUID('4')
  roomId!: string;

  @ApiProperty({ example: '2026-12-01' })
  @IsDateString()
  startDate!: string;

  @ApiProperty({ minimum: 1, example: 3 })
  @IsInt()
  @Min(1)
  durationMonths!: number;

  @ApiPropertyOptional({
    description: 'Diisi staf/owner jika menempatkan penghuni tertentu',
  })
  @IsOptional()
  @IsUUID('4')
  primaryUserId?: string;

  @ApiPropertyOptional({ example: '1500000.00' })
  @IsOptional()
  @IsNumberString()
  agreedPrice?: string;
}
