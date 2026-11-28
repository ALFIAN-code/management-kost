import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsArray, IsOptional, IsString, MaxLength } from 'class-validator';

export class CreateRoomTypeDto {
  @ApiProperty({ example: 'Deluxe AC' })
  @IsString()
  @MaxLength(150)
  name!: string;

  @ApiPropertyOptional({ example: ['AC', 'WiFi', 'Kamar Mandi Dalam'] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  facilities?: string[];
}
