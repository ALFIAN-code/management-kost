import {
  Body,
  Controller,
  Get,
  Headers,
  Param,
  ParseUUIDPipe,
  Post,
  Query,
} from '@nestjs/common';
import { ApiBearerAuth, ApiHeader, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentBuildingId } from '../../common/decorators/current-building-id.decorator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequireBuilding } from '../../common/decorators/require-building.decorator';
import { RequirePermissions } from '../../common/decorators/require-permissions.decorator';
import type { AuthenticatedUser } from '../../gateway/ports/query-gateway.port';
import { AddOccupancyMemberDto } from './dto/add-occupancy-member.dto';
import { CreateOccupancyDto } from './dto/create-occupancy.dto';
import { ListOccupanciesQueryDto } from './dto/list-occupancies-query.dto';
import { LeaseService } from './lease.service';

@ApiTags('Lease & Occupancy')
@ApiBearerAuth()
@Controller()
export class LeaseController {
  constructor(private readonly leaseService: LeaseService) {}

  @Get('occupancies/my')
  @ApiOperation({ summary: 'Daftar riwayat kontrak sewa milik pengguna aktif' })
  listMyOccupancies(@CurrentUser() user: AuthenticatedUser) {
    return this.leaseService.listMyOccupancies(user);
  }

  @Post('occupancies')
  @ApiHeader({ name: 'X-Building-ID', required: false })
  @ApiOperation({
    summary: 'Ajukan pemesanan atau tempatkan penghuni ke unit kamar',
  })
  createOccupancy(
    @Headers('x-building-id') headerBuildingId: string | undefined,
    @Body() dto: CreateOccupancyDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.leaseService.createOccupancy(headerBuildingId, dto, user);
  }

  @Get('occupancies')
  @RequireBuilding()
  @RequirePermissions('occupancy:read')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  listOccupancies(
    @CurrentBuildingId() buildingId: string,
    @Query() query: ListOccupanciesQueryDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.leaseService.listOccupancies(buildingId, query, user);
  }

  @Get('occupancies/:id')
  @RequireBuilding()
  @RequirePermissions('occupancy:read')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  getOccupancyById(
    @CurrentBuildingId() buildingId: string,
    @Param('id', ParseUUIDPipe) id: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.leaseService.getOccupancyById(buildingId, id, user);
  }

  @Post('occupancies/:id/approve')
  @RequireBuilding()
  @RequirePermissions('occupancy:approve')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  approveOccupancy(
    @CurrentBuildingId() buildingId: string,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.leaseService.approveOccupancy(buildingId, id);
  }

  @Post('occupancies/:id/reject')
  @RequireBuilding()
  @RequirePermissions('occupancy:approve')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  rejectOccupancy(
    @CurrentBuildingId() buildingId: string,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.leaseService.rejectOccupancy(buildingId, id);
  }

  @Post('occupancies/:id/check-in')
  @RequireBuilding()
  @RequirePermissions('occupancy:checkin')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  checkIn(
    @CurrentBuildingId() buildingId: string,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.leaseService.checkIn(buildingId, id);
  }

  @Post('occupancies/:id/check-out')
  @RequireBuilding()
  @RequirePermissions('occupancy:checkout')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  checkOut(
    @CurrentBuildingId() buildingId: string,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.leaseService.checkOut(buildingId, id);
  }

  @Post('occupancies/:id/cancel')
  @RequireBuilding()
  @ApiHeader({ name: 'X-Building-ID', required: true })
  cancel(
    @CurrentBuildingId() buildingId: string,
    @Param('id', ParseUUIDPipe) id: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.leaseService.cancel(buildingId, id, user);
  }

  @Post('occupancies/:id/members')
  @RequireBuilding()
  @RequirePermissions('occupancy:assign')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  addMember(
    @CurrentBuildingId() buildingId: string,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: AddOccupancyMemberDto,
  ) {
    return this.leaseService.addMember(buildingId, id, dto);
  }

  @Get('occupancy-dashboard')
  @RequireBuilding()
  @RequirePermissions('occupancy:read')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  @ApiOperation({ summary: 'F07: Dasbor monitoring denah & okupansi real-time' })
  getDashboard(@CurrentBuildingId() buildingId: string) {
    return this.leaseService.getOccupancyDashboard(buildingId);
  }
}
