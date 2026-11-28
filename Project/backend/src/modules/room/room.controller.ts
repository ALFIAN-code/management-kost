import * as fs from 'node:fs';
import * as path from 'node:path';
import { randomUUID } from 'node:crypto';
import {
  BadRequestException,
  Body,
  Controller,
  Delete,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
  UploadedFile,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import {
  ApiBearerAuth,
  ApiBody,
  ApiConsumes,
  ApiHeader,
  ApiOperation,
  ApiTags,
} from '@nestjs/swagger';
import { diskStorage } from 'multer';
import { CurrentBuildingId } from '../../common/decorators/current-building-id.decorator';
import { RequireBuilding } from '../../common/decorators/require-building.decorator';
import { RequirePermissions } from '../../common/decorators/require-permissions.decorator';
import { AddRoomImageDto } from './dto/add-room-image.dto';
import { BatchCreateRoomsDto } from './dto/batch-create-rooms.dto';
import { CreateRoomTypeDto } from './dto/create-room-type.dto';
import { CreateRoomDto } from './dto/create-room.dto';
import { ListRoomsQueryDto } from './dto/list-rooms-query.dto';
import { UpdateRoomTypeDto } from './dto/update-room-type.dto';
import { UpdateRoomDto } from './dto/update-room.dto';
import { RoomService } from './room.service';

interface UploadedImageFile {
  filename: string;
  mimetype: string;
  size: number;
}

const ROOM_UPLOAD_DIR = path.join(process.cwd(), 'uploads', 'rooms');
const ALLOWED_IMAGE_MIME = new Set(['image/jpeg', 'image/png', 'image/webp']);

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

  @Get('rooms/catalog/:id')
  @ApiOperation({
    summary: 'Detail kamar pada katalog gedung untuk calon penghuni',
  })
  getCatalogRoom(
    @Param('id', ParseUUIDPipe) id: string,
    @Query('buildingId', ParseUUIDPipe) buildingId: string,
  ) {
    return this.roomService.getPublicCatalogRoomById(buildingId, id);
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

  @Post('rooms/batch')
  @RequireBuilding()
  @RequirePermissions('room:write')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  @ApiOperation({ summary: 'Batch generator banyak unit kamar sekaligus' })
  batchCreateRooms(
    @CurrentBuildingId() buildingId: string,
    @Body() dto: BatchCreateRoomsDto,
  ) {
    return this.roomService.batchCreateRooms(buildingId, dto);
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

  @Post('rooms/:id/images/upload')
  @RequireBuilding()
  @RequirePermissions('room:write')
  @ApiHeader({ name: 'X-Building-ID', required: true })
  @ApiConsumes('multipart/form-data')
  @ApiBody({
    schema: {
      type: 'object',
      properties: {
        file: { type: 'string', format: 'binary' },
        isPrimary: { type: 'boolean' },
      },
    },
  })
  @UseInterceptors(
    FileInterceptor('file', {
      storage: diskStorage({
        destination: (_req, _file, cb) => {
          fs.mkdirSync(ROOM_UPLOAD_DIR, { recursive: true });
          cb(null, ROOM_UPLOAD_DIR);
        },
        filename: (_req, file, cb) => {
          const ext = path.extname(file.originalname || '').toLowerCase();
          const safeExt = ['.jpg', '.jpeg', '.png', '.webp'].includes(ext)
            ? ext
            : '.jpg';
          cb(null, `${randomUUID()}${safeExt}`);
        },
      }),
      limits: { fileSize: 5 * 1024 * 1024 },
      fileFilter: (_req, file, cb) => {
        if (!ALLOWED_IMAGE_MIME.has(file.mimetype)) {
          cb(
            new BadRequestException(
              'Format file harus JPG, PNG, atau WEBP (maks 5MB)',
            ),
            false,
          );
          return;
        }
        cb(null, true);
      },
    }),
  )
  uploadRoomImage(
    @CurrentBuildingId() buildingId: string,
    @Param('id', ParseUUIDPipe) id: string,
    @UploadedFile() file: UploadedImageFile | undefined,
    @Body('isPrimary') isPrimaryRaw?: string | boolean,
  ) {
    if (!file) {
      throw new BadRequestException('File foto wajib diunggah');
    }
    const isPrimary =
      isPrimaryRaw === true ||
      isPrimaryRaw === 'true' ||
      isPrimaryRaw === '1';
    return this.roomService.uploadRoomImage(
      buildingId,
      id,
      file.filename,
      isPrimary,
    );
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
