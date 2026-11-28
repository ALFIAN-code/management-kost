import { UnprocessableEntityException } from '@nestjs/common';
import { EventEmitter2 } from '@nestjs/event-emitter';
import { DOMAIN_EVENTS } from '../../gateway/events/domain-events';
import { RoomTypeEntity } from './entities/room-type.entity';
import { RoomEntity } from './entities/room.entity';
import { RoomService } from './room.service';

describe('RoomService', () => {
  const buildingId = '11111111-1111-4111-8111-111111111111';
  const roomTypeId = '22222222-2222-4222-8222-222222222222';

  function createService() {
    const persistChain = { flush: jest.fn().mockResolvedValue(undefined) };
    const em = {
      findOne: jest.fn(),
      find: jest.fn(),
      count: jest.fn().mockResolvedValue(1),
      create: jest.fn((_cls: unknown, data: Record<string, unknown>) => ({
        id: 'room-1',
        ...data,
      })),
      persist: jest.fn().mockReturnValue(persistChain),
      flush: jest.fn().mockResolvedValue(undefined),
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
});
