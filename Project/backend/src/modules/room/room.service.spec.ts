import { UnprocessableEntityException } from '@nestjs/common';
import { EventEmitter2 } from '@nestjs/event-emitter';
import { DOMAIN_EVENTS } from '../../gateway/events/domain-events';
import { RoomImageEntity } from './entities/room-image.entity';
import { RoomTypeEntity } from './entities/room-type.entity';
import { RoomEntity, RoomPhysicalStatus } from './entities/room.entity';
import { RoomService } from './room.service';

describe('RoomService', () => {
  const buildingId = '11111111-1111-4111-8111-111111111111';
  const roomTypeId = '22222222-2222-4222-8222-222222222222';
  const roomId = '33333333-3333-4333-8333-333333333333';

  function createService() {
    const persistChain = { flush: jest.fn().mockResolvedValue(undefined) };
    const em: Record<string, jest.Mock> = {
      findOne: jest.fn(),
      find: jest.fn(),
      findAndCount: jest.fn(),
      count: jest.fn().mockResolvedValue(1),
      create: jest.fn((_cls: unknown, data: Record<string, unknown>) => ({
        id: roomId,
        ...data,
      })),
      persist: jest.fn().mockReturnValue(persistChain),
      flush: jest.fn().mockResolvedValue(undefined),
      removeAndFlush: jest.fn().mockResolvedValue(undefined),
      transactional: jest.fn(async (cb: (tx: unknown) => Promise<unknown>) =>
        cb(em),
      ),
    };
    const eventEmitter = {
      emit: jest.fn(),
    } as unknown as EventEmitter2;

    return {
      service: new RoomService(em as never, eventEmitter),
      em,
      eventEmitter,
    };
  }

  it('membuat dan menghapus tipe kamar (menolak hapus tipe yang masih dipakai kamar)', async () => {
    const { service, em } = createService();
    em.findOne.mockResolvedValue({ id: roomTypeId, buildingId });

    const created = await service.createRoomType(buildingId, {
      name: 'Deluxe AC',
      facilities: ['AC', 'WiFi'],
    });
    expect(created.name).toBe('Deluxe AC');

    em.count.mockResolvedValue(2);
    await expect(service.deleteRoomType(buildingId, roomTypeId)).rejects.toThrow(
      UnprocessableEntityException,
    );

    em.count.mockResolvedValue(0);
    await expect(service.deleteRoomType(buildingId, roomTypeId)).resolves.toEqual({
      deleted: true,
    });
  });

  it('membuat kamar baru dan memancarkan event room.count_changed', async () => {
    const { service, em, eventEmitter } = createService();
    em.findOne.mockImplementation(async (entity: unknown) => {
      if (entity === RoomTypeEntity) return { id: roomTypeId, buildingId };
      if (entity === RoomEntity) return null;
      return null;
    });

    const room = await service.createRoom(buildingId, {
      roomTypeId,
      roomNumber: 'A101',
      floor: 1,
      capacity: 1,
      basePrice: '1500000.00',
    });

    expect(room.roomNumber).toBe('A101');
    expect(eventEmitter.emit).toHaveBeenCalledWith(
      DOMAIN_EVENTS.ROOM_COUNT_CHANGED,
      { buildingId, totalRooms: 1 },
    );
  });

  it('menolak nomor kamar duplikat dalam satu gedung dengan HTTP 422', async () => {
    const { service, em } = createService();
    em.findOne.mockImplementation(async (entity: unknown) => {
      if (entity === RoomTypeEntity) return { id: roomTypeId, buildingId };
      if (entity === RoomEntity) return { id: 'existing-room' };
      return null;
    });

    await expect(
      service.createRoom(buildingId, {
        roomTypeId,
        roomNumber: 'A101',
        floor: 1,
        capacity: 1,
        basePrice: '1500000.00',
      }),
    ).rejects.toThrow(UnprocessableEntityException);
  });

  it('updateRoom mengubah status fisik dan deleteRoom memancarkan room.count_changed', async () => {
    const { service, em, eventEmitter } = createService();
    const room = Object.assign(new RoomEntity(), {
      id: roomId,
      buildingId,
      roomNumber: 'A101',
      physicalStatus: RoomPhysicalStatus.AVAILABLE,
    });
    em.findOne.mockResolvedValue(room);
    em.count.mockResolvedValue(0);

    const updated = await service.updateRoom(buildingId, roomId, {
      physicalStatus: RoomPhysicalStatus.UNDER_MAINTENANCE,
    });
    expect(updated.physicalStatus).toBe(RoomPhysicalStatus.UNDER_MAINTENANCE);

    await service.deleteRoom(buildingId, roomId);
    expect(eventEmitter.emit).toHaveBeenCalledWith(
      DOMAIN_EVENTS.ROOM_COUNT_CHANGED,
      { buildingId, totalRooms: 0 },
    );
  });

  it('addRoomImage mereset isPrimary foto lama ketika foto baru isPrimary: true', async () => {
    const { service, em } = createService();
    const oldImg = Object.assign(new RoomImageEntity(), {
      id: 'img-old',
      isPrimary: true,
    });
    em.findOne.mockResolvedValue({ id: roomId, buildingId });
    em.find.mockResolvedValue([oldImg]);

    await service.addRoomImage(buildingId, roomId, {
      imageUrl: 'https://cdn.example.com/room.jpg',
      isPrimary: true,
    });

    expect(oldImg.isPrimary).toBe(false);
    expect(em.create).toHaveBeenCalledWith(
      RoomImageEntity,
      expect.objectContaining({ isPrimary: true }),
    );
  });

  it('listRooms mengembalikan pagination meta dan findRoomForLease mengembalikan ringkasan', async () => {
    const { service, em } = createService();
    em.findAndCount.mockResolvedValue([[{ id: roomId, roomNumber: 'A101' }], 1]);

    const paginated = await service.listRooms(buildingId, {
      page: 1,
      limit: 20,
    });
    expect(paginated.meta).toEqual({
      page: 1,
      limit: 20,
      total: 1,
      totalPages: 1,
    });

    em.findOne.mockResolvedValue({
      id: roomId,
      buildingId,
      roomNumber: 'A101',
      floor: 1,
      capacity: 2,
      physicalStatus: 'available',
      basePrice: '1500000.00',
      roomType: { name: 'Deluxe AC' },
    });
    const summary = await service.findRoomForLease(buildingId, roomId);
    expect(summary?.roomTypeName).toBe('Deluxe AC');
    expect(summary?.capacity).toBe(2);
  });

  it('batchCreateRooms membuat banyak kamar dan menolak duplikat nomor kamar (422)', async () => {
    const { service, em, eventEmitter } = createService();
    em.findOne.mockResolvedValue({ id: roomTypeId, buildingId });
    em.find.mockResolvedValueOnce([]);

    const created = await service.batchCreateRooms(buildingId, {
      roomTypeId,
      prefix: 'B',
      startNumber: 201,
      count: 3,
      floor: 2,
      capacity: 1,
      basePrice: '1200000.00',
    });

    expect(created).toHaveLength(3);
    expect(created.map((r) => r.roomNumber)).toEqual(['B201', 'B202', 'B203']);
    expect(eventEmitter.emit).toHaveBeenCalledWith(
      DOMAIN_EVENTS.ROOM_COUNT_CHANGED,
      { buildingId, totalRooms: 1 },
    );

    em.find.mockResolvedValueOnce([{ roomNumber: 'B202' }]);
    await expect(
      service.batchCreateRooms(buildingId, {
        roomTypeId,
        prefix: 'B',
        startNumber: 201,
        count: 3,
        floor: 2,
        capacity: 1,
        basePrice: '1200000.00',
      }),
    ).rejects.toThrow(UnprocessableEntityException);
  });

  it('uploadRoomImage menyimpan path lokal /uploads/rooms/ dan getPublicCatalogRoomById mengembalikan detail', async () => {
    const { service, em } = createService();
    em.findOne.mockResolvedValue({ id: roomId, buildingId, roomNumber: 'A101' });
    em.find.mockResolvedValue([]);

    const img = await service.uploadRoomImage(buildingId, roomId, 'foto1.jpg');
    expect(img.imageUrl).toBe('/uploads/rooms/foto1.jpg');
    expect(img.isPrimary).toBe(true);

    const detail = await service.getPublicCatalogRoomById(buildingId, roomId);
    expect(detail.roomNumber).toBe('A101');
  });
});
