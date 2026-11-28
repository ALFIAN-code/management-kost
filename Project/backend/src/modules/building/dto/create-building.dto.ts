import { ApiProperty } from '@nestjs/swagger';
import { IsString, Matches, MaxLength } from 'class-validator';

export class CreateBuildingDto {
  @ApiProperty({ example: 'GDG-A' })
  @IsString()
  @MaxLength(50)
  @Matches(/^[A-Za-z0-9_-]+$/, {
    message: 'Kode gedung hanya boleh berisi huruf, angka, strip, dan underscore',
  })
  code!: string;

  @ApiProperty({ example: 'Kost Melati Utama' })
  @IsString()
  @MaxLength(255)
  name!: string;

  @ApiProperty({ example: 'Jl. Sukolilo No. 12, Surabaya' })
  @IsString()
  address!: string;
}
