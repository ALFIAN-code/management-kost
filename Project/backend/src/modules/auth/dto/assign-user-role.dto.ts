import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsOptional, IsUUID } from 'class-validator';

export class AssignUserRoleDto {
  @ApiProperty()
  @IsUUID('4')
  roleId!: string;

  @ApiPropertyOptional({
    nullable: true,
    description: 'Null hanya untuk role global seperti owner',
  })
  @IsOptional()
  @IsUUID('4')
  buildingId?: string | null;
}
