import * as fs from 'node:fs/promises';
import * as path from 'node:path';
import { EntityManager, FilterQuery } from '@mikro-orm/postgresql';
import {
  Injectable,
  NotFoundException,
  UnprocessableEntityException,
} from '@nestjs/common';
import { EventEmitter2 } from '@nestjs/event-emitter';
import { DOMAIN_EVENTS } from '../../gateway/events/domain-events';
import type {
  RoomQueryPort,
  RoomSummaryForLease,
} from '../../gateway/ports/query-gateway.port';
import { AddRoomImageDto } from './dto/add-room-image.dto';
import { BatchCreateRoomsDto } from './dto/batch-create-rooms.dto';
import { CreateRoomTypeDto } from './dto/create-room-type.dto';
import { CreateRoomDto } from './dto/create-room.dto';
import { ListRoomsQueryDto } from './dto/list-rooms-query.dto';
import { UpdateRoomTypeDto } from './dto/update-room-type.dto';
import { UpdateRoomDto } from './dto/update-room.dto';
import { RoomImageEntity } from './entities/room-image.entity';
import { RoomTypeEntity } from './entities/room-type.entity';
import { RoomEntity, RoomPhysicalStatus } from './entities/room.entity';

@Injectable()
export class RoomService implements RoomQueryPort {
  constructor(
    private readonly em: EntityManager,
    private readonly eventEmitter: EventEmitter2,
  ) {}

  async findRoomForLease(
    buildingId: string,
    roomId: string,
  ): Promise<RoomSummaryForLease | null> {
    const room = await this.em.findOne(
      RoomEntity,
      { id: roomId, buildingId },
      { populate: ['roomType'] },
    );
    if (!room) {
      return null;
    }
    return {
      id: room.id,
      buildingId: room.buildingId,
      roomNumber: room.roomNumber,
      floor: room.floor,
      capacity: room.capacity,
      physicalStatus: room.physicalStatus,
      basePrice: room.basePrice,
      roomTypeName: room.roomType.name,
    };
  }

  async listRoomsSummaryByBuilding(
    buildingId: string,
  ): Promise<RoomSummaryForLease[]> {
    const rooms = await this.em.find(
      RoomEntity,
      { buildingId },
      { populate: ['roomType'], orderBy: { floor: 'ASC', roomNumber: 'ASC' } },
    );
    return rooms.map((room) => ({
      id: room.id,
      buildingId: room.buildingId,
      roomNumber: room.roomNumber,
      floor: room.floor,
      capacity: room.capacity,
      physicalStatus: room.physicalStatus,
      basePrice: room.basePrice,
      roomTypeName: room.roomType.name,
    }));
  }

  async listRoomTypes(buildingId: string) {
    return this.em.find(
      RoomTypeEntity,
      { buildingId },
      { orderBy: { name: 'ASC' } },
    );
  }

  async createRoomType(buildingId: string, dto: CreateRoomTypeDto) {
    const roomType = this.em.create(RoomTypeEntity, {
      buildingId,
      name: dto.name,
      facilities: dto.facilities ?? [],
    });
    await this.em.persist(roomType).flush();
    return roomType;
  }

  async updateRoomType(
    buildingId: string,
    id: string,
    dto: UpdateRoomTypeDto,
  ) {
    const roomType = await this.em.findOne(RoomTypeEntity, { id, buildingId });
    if (!roomType) {
      throw new NotFoundException('Tipe kamar tidak ditemukan');
    }
    if (dto.name !== undefined) roomType.name = dto.name;
    if (dto.facilities !== undefined) roomType.facilities = dto.facilities;
    await this.em.flush();
    return roomType;
  }

  async deleteRoomType(
    buildingId: string,
    id: string,
  ): Promise<{ deleted: true }> {
    const roomType = await this.em.findOne(RoomTypeEntity, { id, buildingId });
    if (!roomType) {
      throw new NotFoundException('Tipe kamar tidak ditemukan');
    }
    const usedCount = await this.em.count(RoomEntity, { roomType });
    if (usedCount > 0) {
      throw new UnprocessableEntityException({
        message: 'Validasi gagal',
        errors: {
          roomType: ['Tipe kamar masih dipakai oleh unit kamar aktif'],
        },
      });
    }
    await this.em.removeAndFlush(roomType);
    return { deleted: true };
  }

  async listPublicCatalog(buildingId: string) {
    return this.em.find(
      RoomEntity,
      { buildingId, physicalStatus: RoomPhysicalStatus.AVAILABLE },
      {
        populate: ['roomType', 'images'],
        orderBy: { floor: 'ASC', roomNumber: 'ASC' },
      },
    );
  }

  async getPublicCatalogRoomById(buildingId: string, id: string) {
    const room = await this.em.findOne(
      RoomEntity,
      { id, buildingId },
      { populate: ['roomType', 'images'] },
    );
    if (!room) {
      throw new NotFoundException('Kamar tidak ditemukan pada katalog gedung');
    }
    return room;
  }

  async listRooms(buildingId: string, query: ListRoomsQueryDto) {
    const where: FilterQuery<RoomEntity> = { buildingId };
    if (query.floor !== undefined) where.floor = query.floor;
    if (query.roomTypeId !== undefined) where.roomType = query.roomTypeId;
    if (query.physicalStatus !== undefined) {
      where.physicalStatus = query.physicalStatus;
    }
    if (query.q) {
      where.roomNumber = { $ilike: `%${query.q}%` };
    }

    const offset = (query.page - 1) * query.limit;
    const [items, total] = await this.em.findAndCount(RoomEntity, where, {
      populate: ['roomType', 'images'],
      limit: query.limit,
      offset,
      orderBy: { floor: 'ASC', roomNumber: 'ASC' },
    });

    return {
      items,
      meta: {
        page: query.page,
        limit: query.limit,
        total,
        totalPages: Math.max(1, Math.ceil(total / query.limit)),
      },
    };
  }

  async getRoomById(buildingId: string, id: string) {
    const room = await this.em.findOne(
      RoomEntity,
      { id, buildingId },
      { populate: ['roomType', 'images'] },
    );
    if (!room) {
      throw new NotFoundException('Kamar tidak ditemukan');
    }
    return room;
  }

  async createRoom(buildingId: string, dto: CreateRoomDto) {
    const roomType = await this.em.findOne(RoomTypeEntity, {
      id: dto.roomTypeId,
      buildingId,
    });
    if (!roomType) {
      throw new NotFoundException(
        'Tipe kamar tidak ditemukan pada gedung ini',
      );
    }

    const dup = await this.em.findOne(RoomEntity, {
      buildingId,
      roomNumber: dto.roomNumber,
    });
    if (dup) {
      throw new UnprocessableEntityException({
        message: 'Validasi gagal',
        errors: { roomNumber: ['Nomor kamar sudah digunakan di gedung ini'] },
      });
    }

    const room = this.em.create(RoomEntity, {
      buildingId,
      roomType,
      roomNumber: dto.roomNumber,
      floor: dto.floor,
      capacity: dto.capacity,
      basePrice: dto.basePrice,
      physicalStatus: dto.physicalStatus ?? RoomPhysicalStatus.AVAILABLE,
      description: dto.description ?? null,
    });
    await this.em.persist(room).flush();

    await this.emitRoomCountChanged(buildingId);
    return room;
  }

  async batchCreateRooms(buildingId: string, dto: BatchCreateRoomsDto) {
    const roomType = await this.em.findOne(RoomTypeEntity, {
      id: dto.roomTypeId,
      buildingId,
    });
    if (!roomType) {
      throw new NotFoundException(
        'Tipe kamar tidak ditemukan pada gedung ini',
      );
    }

    const generatedNumbers = Array.from(
      { length: dto.count },
      (_, idx) => `${dto.prefix.trim()}${dto.startNumber + idx}`,
    );

    const existing = await this.em.find(RoomEntity, {
      buildingId,
      roomNumber: { $in: generatedNumbers },
    });
    if (existing.length > 0) {
      const conflicts = existing.map((r) => r.roomNumber).join(', ');
      throw new UnprocessableEntityException({
        message: 'Validasi gagal',
        errors: {
          roomNumber: [`Nomor kamar sudah digunakan di gedung ini: ${conflicts}`],
        },
      });
    }

    const created = await this.em.transactional(async (tx) => {
      const rooms = generatedNumbers.map((roomNumber) =>
        tx.create(RoomEntity, {
          buildingId,
          roomType,
          roomNumber,
          floor: dto.floor,
          capacity: dto.capacity,
          basePrice: dto.basePrice,
          physicalStatus: RoomPhysicalStatus.AVAILABLE,
          description: dto.description ?? null,
        }),
      );
      for (const r of rooms) {
        tx.persist(r);
      }
      await tx.flush();
      return rooms;
    });

    await this.emitRoomCountChanged(buildingId);
    return created;
  }

  async updateRoom(buildingId: string, id: string, dto: UpdateRoomDto) {
    const room = await this.em.findOne(RoomEntity, { id, buildingId });
    if (!room) {
      throw new NotFoundException('Kamar tidak ditemukan');
    }

    if (dto.roomTypeId !== undefined) {
      const roomType = await this.em.findOne(RoomTypeEntity, {
        id: dto.roomTypeId,
        buildingId,
      });
      if (!roomType) {
        throw new NotFoundException(
          'Tipe kamar tidak ditemukan pada gedung ini',
        );
      }
      room.roomType = roomType;
    }

    if (dto.roomNumber !== undefined && dto.roomNumber !== room.roomNumber) {
      const dup = await this.em.findOne(RoomEntity, {
        buildingId,
        roomNumber: dto.roomNumber,
      });
      if (dup) {
        throw new UnprocessableEntityException({
          message: 'Validasi gagal',
          errors: {
            roomNumber: ['Nomor kamar sudah digunakan di gedung ini'],
          },
        });
      }
      room.roomNumber = dto.roomNumber;
    }

    if (dto.floor !== undefined) room.floor = dto.floor;
    if (dto.capacity !== undefined) room.capacity = dto.capacity;
    if (dto.basePrice !== undefined) room.basePrice = dto.basePrice;
    if (dto.physicalStatus !== undefined) {
      room.physicalStatus = dto.physicalStatus;
    }
    if (dto.description !== undefined) room.description = dto.description;

    await this.em.flush();
    return room;
  }

  async deleteRoom(buildingId: string, id: string): Promise<{ deleted: true }> {
    const room = await this.em.findOne(RoomEntity, { id, buildingId });
    if (!room) {
      throw new NotFoundException('Kamar tidak ditemukan');
    }
    await this.em.removeAndFlush(room);
    await this.emitRoomCountChanged(buildingId);
    return { deleted: true };
  }

  async addRoomImage(buildingId: string, roomId: string, dto: AddRoomImageDto) {
    const room = await this.em.findOne(RoomEntity, { id: roomId, buildingId });
    if (!room) {
      throw new NotFoundException('Kamar tidak ditemukan');
    }

    if (dto.isPrimary) {
      const existingImages = await this.em.find(RoomImageEntity, { room });
      for (const img of existingImages) {
        img.isPrimary = false;
      }
    }

    const image = this.em.create(RoomImageEntity, {
      room,
      imageUrl: dto.imageUrl,
      isPrimary: dto.isPrimary ?? false,
      sortOrder: dto.sortOrder ?? 0,
    });
    await this.em.persist(image).flush();
    return image;
  }

  async uploadRoomImage(
    buildingId: string,
    roomId: string,
    filename: string,
    isPrimary?: boolean,
  ) {
    const room = await this.em.findOne(RoomEntity, { id: roomId, buildingId });
    if (!room) {
      throw new NotFoundException('Kamar tidak ditemukan');
    }

    const existingImages = await this.em.find(RoomImageEntity, { room });
    const shouldBePrimary = Boolean(isPrimary) || existingImages.length === 0;
    if (shouldBePrimary) {
      for (const img of existingImages) {
        img.isPrimary = false;
      }
    }

    // TODO(storage): Ganti path relatif /uploads/rooms/ dengan presigned/public URL Object Storage (MinIO/S3)
    const image = this.em.create(RoomImageEntity, {
      room,
      imageUrl: `/uploads/rooms/${filename}`,
      isPrimary: shouldBePrimary,
      sortOrder: existingImages.length,
    });
    await this.em.persist(image).flush();
    return image;
  }

  async deleteRoomImage(
    buildingId: string,
    roomId: string,
    imageId: string,
  ): Promise<{ deleted: true }> {
    const room = await this.em.findOne(RoomEntity, { id: roomId, buildingId });
    if (!room) {
      throw new NotFoundException('Kamar tidak ditemukan');
    }
    const image = await this.em.findOne(RoomImageEntity, {
      id: imageId,
      room,
    });
    if (!image) {
      throw new NotFoundException('Foto kamar tidak ditemukan');
    }
    const localPrefix = '/uploads/rooms/';
    const imageUrl = image.imageUrl;
    await this.em.removeAndFlush(image);

    if (imageUrl.startsWith(localPrefix)) {
      const safeFilename = path.basename(imageUrl);
      const filePath = path.join(process.cwd(), 'uploads', 'rooms', safeFilename);
      await fs.unlink(filePath).catch(() => undefined);
    }
    return { deleted: true };
  }

  private async emitRoomCountChanged(buildingId: string): Promise<void> {
    const totalRooms = await this.em.count(RoomEntity, { buildingId });
    this.eventEmitter.emit(DOMAIN_EVENTS.ROOM_COUNT_CHANGED, {
      buildingId,
      totalRooms,
    });
  }
}
