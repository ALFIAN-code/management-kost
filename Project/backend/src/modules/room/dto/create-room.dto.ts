import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsEnum,
  IsInt,
  IsNumberString,
  IsOptional,
  IsString,
  IsUUID,
  MaxLength,
  Min,
} from 'class-validator';
import { RoomPhysicalStatus } from '../entities/room.entity';

export class CreateRoomDto {
  @ApiProperty()
  @IsUUID('4')
  roomTypeId!: string;

  @ApiProperty({ example: 'A101' })
  @IsString()
  @MaxLength(50)
  roomNumber!: string;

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

  @ApiPropertyOptional({ enum: RoomPhysicalStatus })
  @IsOptional()
  @IsEnum(RoomPhysicalStatus)
  physicalStatus?: RoomPhysicalStatus;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  description?: string;
}
