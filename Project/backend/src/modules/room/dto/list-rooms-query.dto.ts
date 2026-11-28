import { ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsEnum, IsInt, IsOptional, IsUUID, Min } from 'class-validator';
import { PaginationQueryDto } from '../../../common/dto/pagination-query.dto';
import { RoomPhysicalStatus } from '../entities/room.entity';

export class ListRoomsQueryDto extends PaginationQueryDto {
  @ApiPropertyOptional()
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  floor?: number;

  @ApiPropertyOptional()
  @IsOptional()
  @IsUUID('4')
  roomTypeId?: string;

  @ApiPropertyOptional({ enum: RoomPhysicalStatus })
  @IsOptional()
  @IsEnum(RoomPhysicalStatus)
  physicalStatus?: RoomPhysicalStatus;
}
