import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsEnum, IsOptional, IsUUID } from 'class-validator';
import { PaginationQueryDto } from '../../../common/dto/pagination-query.dto';
import { OccupancyStatus } from '../entities/occupancy.entity';

export class ListOccupanciesQueryDto extends PaginationQueryDto {
  @ApiPropertyOptional({ enum: OccupancyStatus })
  @IsOptional()
  @IsEnum(OccupancyStatus)
  status?: OccupancyStatus;

  @ApiPropertyOptional()
  @IsOptional()
  @IsUUID('4')
  roomId?: string;
}
