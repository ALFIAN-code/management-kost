import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/require-permissions.decorator';
import type { AuthenticatedUser } from '../../gateway/ports/query-gateway.port';
import { AuthService } from './auth.service';
import { AssignUserRoleDto } from './dto/assign-user-role.dto';
import { CreateRoleDto } from './dto/create-role.dto';
import { CreateStaffDto } from './dto/create-staff.dto';
import { UpdateRoleDto } from './dto/update-role.dto';

@ApiTags('RBAC & Staff')
@ApiBearerAuth()
@Controller()
export class RbacController {
  constructor(private readonly authService: AuthService) {}

  @Get('permissions')
  @RequirePermissions('rbac:read')
  @ApiOperation({ summary: 'Daftar seluruh izin granular per modul' })
  listPermissions(@Query('module') moduleFilter?: string) {
    return this.authService.listPermissions(moduleFilter);
  }

  @Get('roles')
  @RequirePermissions('rbac:read')
  @ApiOperation({ summary: 'Daftar seluruh role beserta izin aktifnya' })
  listRoles() {
    return this.authService.listRoles();
  }

  @Post('roles')
  @RequirePermissions('rbac:write')
  @ApiOperation({ summary: 'Buat peran kustom baru (Dynamic RBAC)' })
  createRole(@Body() dto: CreateRoleDto) {
    return this.authService.createRole(dto);
  }

  @Patch('roles/:id')
  @RequirePermissions('rbac:write')
  @ApiOperation({ summary: 'Perbarui peran dan daftar izinnya' })
  updateRole(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: UpdateRoleDto,
  ) {
    return this.authService.updateRole(id, dto);
  }

  @Delete('roles/:id')
  @RequirePermissions('rbac:write')
  @ApiOperation({ summary: 'Hapus peran kustom (role sistem dilindungi)' })
  deleteRole(@Param('id', ParseUUIDPipe) id: string) {
    return this.authService.deleteRole(id);
  }

  @Get('users')
  @RequirePermissions('staff:manage')
  @ApiOperation({ summary: 'Daftar pengguna beserta role per gedung' })
  listUsers(@Query('buildingId') buildingId?: string) {
    return this.authService.listUsers(buildingId);
  }

  @Post('users/:id/roles')
  @RequirePermissions('rbac:write')
  @ApiOperation({ summary: 'Tugaskan role ke pengguna (opsional per gedung)' })
  assignRole(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: AssignUserRoleDto,
    @CurrentUser() actor: AuthenticatedUser,
  ) {
    return this.authService.assignRole(id, dto, actor);
  }

  @Delete('users/:id/roles/:userRoleId')
  @RequirePermissions('rbac:write')
  @ApiOperation({ summary: 'Cabut penugasan role dari pengguna' })
  revokeRole(
    @Param('id', ParseUUIDPipe) id: string,
    @Param('userRoleId', ParseUUIDPipe) userRoleId: string,
  ) {
    return this.authService.revokeRole(id, userRoleId);
  }

  @Post('staff')
  @RequirePermissions('staff:manage')
  @ApiOperation({
    summary: 'Daftarkan akun staf baru ke Keycloak Admin API & RBAC DB',
  })
  createStaff(
    @Body() dto: CreateStaffDto,
    @CurrentUser() actor: AuthenticatedUser,
  ) {
    return this.authService.createStaff(dto, actor);
  }
}
