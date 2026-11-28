import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/require-permissions.decorator';
import type { AuthenticatedUser } from '../../gateway/ports/query-gateway.port';
import { BuildingService } from './building.service';
import { CreateBuildingDto } from './dto/create-building.dto';
import { UpdateBuildingSettingsDto } from './dto/update-building-settings.dto';
import { UpdateBuildingDto } from './dto/update-building.dto';

@ApiTags('Buildings')
@ApiBearerAuth()
@Controller('buildings')
export class BuildingController {
  constructor(private readonly buildingService: BuildingService) {}

  @Get('catalog')
  @ApiOperation({
    summary: 'Daftar katalog gedung beserta ringkasan kebijakan sewa',
  })
  listPublicCatalog() {
    return this.buildingService.listPublicCatalog();
  }

  @Get()
  @ApiOperation({
    summary: 'Daftar gedung yang dapat diakses oleh pengguna aktif',
  })
  listBuildings(@CurrentUser() user: AuthenticatedUser) {
    return this.buildingService.listBuildings(user);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Detail gedung beserta pengaturannya' })
  getBuildingById(
    @Param('id', ParseUUIDPipe) id: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.buildingService.getBuildingById(id, user);
  }

  @Post()
  @RequirePermissions('building:write')
  @ApiOperation({ summary: 'Tambah gedung baru beserta konfigurasi default' })
  createBuilding(@Body() dto: CreateBuildingDto) {
    return this.buildingService.createBuilding(dto);
  }

  @Patch(':id')
  @RequirePermissions('building:write')
  @ApiOperation({ summary: 'Perbarui informasi dasar gedung' })
  updateBuilding(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: UpdateBuildingDto,
  ) {
    return this.buildingService.updateBuilding(id, dto);
  }

  @Delete(':id')
  @RequirePermissions('building:write')
  @ApiOperation({ summary: 'Hapus gedung' })
  deleteBuilding(@Param('id', ParseUUIDPipe) id: string) {
    return this.buildingService.deleteBuilding(id);
  }

  @Get(':id/settings')
  @RequirePermissions('building:read')
  @ApiOperation({ summary: 'Ambil pengaturan kebijakan & saklar modul gedung' })
  getSettings(@Param('id', ParseUUIDPipe) id: string) {
    return this.buildingService.getSettings(id);
  }

  @Patch(':id/settings')
  @RequirePermissions('building:settings')
  @ApiOperation({
    summary: 'Perbarui kebijakan booking/DP/refund dan saklar modul gedung',
  })
  updateSettings(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: UpdateBuildingSettingsDto,
  ) {
    return this.buildingService.updateSettings(id, dto);
  }
}
