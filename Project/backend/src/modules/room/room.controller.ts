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
import { ApiBearerAuth, ApiHeader, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentBuildingId } from '../../common/decorators/current-building-id.decorator';
import { RequireBuilding } from '../../common/decorators/require-building.decorator';
import { RequirePermissions } from '../../common/decorators/require-permissions.decorator';
import { AddRoomImageDto } from './dto/add-room-image.dto';
import { CreateRoomTypeDto } from './dto/create-room-type.dto';
import { CreateRoomDto } from './dto/create-room.dto';
import { ListRoomsQueryDto } from './dto/list-rooms-query.dto';
import { UpdateRoomTypeDto } from './dto/update-room-type.dto';
import { UpdateRoomDto } from './dto/update-room.dto';
import { RoomService } from './room.service';

@ApiTags('Rooms')
@ApiBearerAuth()
@Controller()
export class RoomController {
  constructor(private readonly roomService: RoomService) {}

  @Get('rooms/catalog')
  @ApiOperation({
    summary: 'Katalog kamar tersedia pada gedung tertentu untuk calon penghuni',
  })
  listCatalog(@Query('buildingId', ParseUUIDPipe) buildingId: string) {
    return this.roomService.listPublicCatalog(buildingId);
  }

  @Get('room-types')
  @RequireBuilding()
  @RequirePermissions('room:read')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  listRoomTypes(@CurrentBuildingId() buildingId: string) {
    return this.roomService.listRoomTypes(buildingId);
  }

  @Post('room-types')
  @RequireBuilding()
  @RequirePermissions('room:write')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  createRoomType(
    @CurrentBuildingId() buildingId: string,
    @Body() dto: CreateRoomTypeDto,
  ) {
    return this.roomService.createRoomType(buildingId, dto);
  }

  @Patch('room-types/:id')
  @RequireBuilding()
  @RequirePermissions('room:write')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  updateRoomType(
    @CurrentBuildingId() buildingId: string,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: UpdateRoomTypeDto,
  ) {
    return this.roomService.updateRoomType(buildingId, id, dto);
  }

  @Delete('room-types/:id')
  @RequireBuilding()
  @RequirePermissions('room:delete')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  deleteRoomType(
    @CurrentBuildingId() buildingId: string,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.roomService.deleteRoomType(buildingId, id);
  }

  @Get('rooms')
  @RequireBuilding()
  @RequirePermissions('room:read')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  listRooms(
    @CurrentBuildingId() buildingId: string,
    @Query() query: ListRoomsQueryDto,
  ) {
    return this.roomService.listRooms(buildingId, query);
  }

  @Get('rooms/:id')
  @RequireBuilding()
  @RequirePermissions('room:read')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  getRoomById(
    @CurrentBuildingId() buildingId: string,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.roomService.getRoomById(buildingId, id);
  }

  @Post('rooms')
  @RequireBuilding()
  @RequirePermissions('room:write')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  createRoom(
    @CurrentBuildingId() buildingId: string,
    @Body() dto: CreateRoomDto,
  ) {
    return this.roomService.createRoom(buildingId, dto);
  }

  @Patch('rooms/:id')
  @RequireBuilding()
  @RequirePermissions('room:write')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  updateRoom(
    @CurrentBuildingId() buildingId: string,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: UpdateRoomDto,
  ) {
    return this.roomService.updateRoom(buildingId, id, dto);
  }

  @Delete('rooms/:id')
  @RequireBuilding()
  @RequirePermissions('room:delete')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  deleteRoom(
    @CurrentBuildingId() buildingId: string,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.roomService.deleteRoom(buildingId, id);
  }

  @Post('rooms/:id/images')
  @RequireBuilding()
  @RequirePermissions('room:write')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  addRoomImage(
    @CurrentBuildingId() buildingId: string,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: AddRoomImageDto,
  ) {
    return this.roomService.addRoomImage(buildingId, id, dto);
  }

  @Delete('rooms/:id/images/:imageId')
  @RequireBuilding()
  @RequirePermissions('room:delete')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  deleteRoomImage(
    @CurrentBuildingId() buildingId: string,
    @Param('id', ParseUUIDPipe) id: string,
    @Param('imageId', ParseUUIDPipe) imageId: string,
  ) {
    return this.roomService.deleteRoomImage(buildingId, id, imageId);
  }
}
