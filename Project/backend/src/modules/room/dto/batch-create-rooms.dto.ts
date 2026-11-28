import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsInt,
  IsNumberString,
  IsOptional,
  IsString,
  IsUUID,
  Max,
  MaxLength,
  Min,
} from 'class-validator';

export class BatchCreateRoomsDto {
  @ApiProperty()
  @IsUUID('4')
  roomTypeId!: string;

  @ApiProperty({ example: 'A' })
  @IsString()
  @MaxLength(10)
  prefix!: string;

  @ApiProperty({ default: 101, minimum: 1 })
  @IsInt()
  @Min(1)
  startNumber = 101;

  @ApiProperty({ default: 5, minimum: 1, maximum: 50 })
  @IsInt()
  @Min(1)
  @Max(50)
  count = 5;

  @ApiProperty({ default: 1, minimum: 1 })
  @IsInt()
  @Min(1)
  floor = 1;

  @ApiProperty({ default: 1, minimum: 1 })
  @IsInt()
  @Min(1)
  capacity = 1;

  @ApiProperty({ example: '1500000.00' })
  @IsNumberString()
  basePrice!: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  description?: string;
}
