import { UnprocessableEntityException } from '@nestjs/common';
import { EventEmitter2 } from '@nestjs/event-emitter';
import {
  type AuthQueryPort,
  type AuthenticatedUser,
  type BuildingQueryPort,
  type RoomQueryPort,
} from '../../gateway/ports/query-gateway.port';
import { OccupancyEntity, OccupancyStatus } from './entities/occupancy.entity';
import { LeaseService } from './lease.service';

describe('LeaseService', () => {
  const buildingId = '11111111-1111-4111-8111-111111111111';
  const roomId = '22222222-2222-4222-8222-222222222222';
  const resident: AuthenticatedUser = {
    id: 'user-res-1',
    keycloakSub: 'sub-res-1',
    email: 'resident@kost.local',
    name: 'Penghuni Demo',
    isOwner: false,
    roles: [{ roleName: 'resident', buildingId }],
    accessibleBuildingIds: [buildingId],
  };

  function createService(overrides?: {
    isFinanceActive?: boolean;
    minRentalMonths?: number;
    bookingPolicy?: string;
    overlappingCount?: number;
  }) {
    const persistChain = { flush: jest.fn().mockResolvedValue(undefined) };
    const overlapping = Array.from(
      { length: overrides?.overlappingCount ?? 0 },
      (_, idx) => ({ id: `occ-${idx}` }),
    );
    const em: Record<string, jest.Mock> = {
      findOne: jest.fn(),
      find: jest.fn().mockResolvedValue(overlapping),
      count: jest.fn().mockResolvedValue(0),
      execute: jest.fn().mockResolvedValue(undefined),
      create: jest.fn((_cls: unknown, data: Record<string, unknown>) => ({
        id: 'occ-new-1',
        ...data,
      })),
      persist: jest.fn().mockReturnValue(persistChain),
      flush: jest.fn().mockResolvedValue(undefined),
      transactional: jest.fn(async (cb: (tx: unknown) => Promise<unknown>) =>
        cb(em),
      ),
    };

    const eventEmitter = { emit: jest.fn() } as unknown as EventEmitter2;

    const authPort: AuthQueryPort = {
      findOrCreateFromKeycloak: jest.fn(),
      hasBuildingAccess: jest.fn().mockResolvedValue(true),
      getUserPermissions: jest.fn().mockResolvedValue(['room:read']),
      getUsersSummaryByIds: jest.fn().mockResolvedValue({
        'user-res-1': {
          id: 'user-res-1',
          name: 'Penghuni Demo',
          email: 'resident@kost.local',
          phone: null,
        },
      }),
    };

    const buildingPort: BuildingQueryPort = {
      getModuleFlags: jest.fn(),
      buildingExists: jest.fn().mockResolvedValue(true),
      getBuildingPolicy: jest.fn().mockResolvedValue({
        buildingId,
        bookingPolicy: overrides?.bookingPolicy ?? 'SELF_SERVICE_INSTANT',
        minRentalMonths: overrides?.minRentalMonths ?? 1,
        bookingFeeMode: 'FIXED_DP',
        dpAmount: '250000.00',
        dpExpiryHours: 24,
        settlementLeadDays: 3,
        cancellationGraceDays: 14,
        cancellationFeeType: 'PERCENTAGE',
        cancellationFeeValue: '10.00',
        lateCancellationPolicy: 'FORFEIT',
        isFinanceActive: overrides?.isFinanceActive ?? true,
      }),
    };

    const roomPort: RoomQueryPort = {
      findRoomForLease: jest.fn().mockResolvedValue({
        id: roomId,
        buildingId,
        roomNumber: 'A101',
        floor: 1,
        capacity: 1,
        physicalStatus: 'available',
        basePrice: '1500000.00',
        roomTypeName: 'Deluxe AC',
      }),
      listRoomsSummaryByBuilding: jest.fn().mockResolvedValue([
        {
          id: roomId,
          buildingId,
          roomNumber: 'A101',
          floor: 1,
          capacity: 1,
          physicalStatus: 'available',
          basePrice: '1500000.00',
          roomTypeName: 'Deluxe AC',
        },
      ]),
    };

    return {
      service: new LeaseService(
        em as never,
        eventEmitter,
        authPort,
        buildingPort,
        roomPort,
      ),
      em,
      eventEmitter,
    };
  }

  it('menolak durasi di bawah min_rental_months gedung dengan HTTP 422', async () => {
    const { service } = createService({ minRentalMonths: 3 });

    await expect(
      service.createOccupancy(
        buildingId,
        { roomId, startDate: '2026-12-01', durationMonths: 1 },
        resident,
      ),
    ).rejects.toThrow(UnprocessableEntityException);
  });

  it('menolak booking bentrok (advisory lock + pessimistic write) dengan HTTP 422', async () => {
    const { service, em } = createService({ overlappingCount: 1 });

    await expect(
      service.createOccupancy(
        buildingId,
        { roomId, startDate: '2026-12-01', durationMonths: 1 },
        resident,
      ),
    ).rejects.toThrow(UnprocessableEntityException);
    expect(em.execute).toHaveBeenCalledWith(
      'SELECT pg_advisory_xact_lock(hashtext(?))',
      [roomId],
    );
  });

  it('Skenario E: saat Finance nonaktif, booking langsung berstatus reserved tanpa pending_payment', async () => {
    const { service } = createService({
      isFinanceActive: false,
      bookingPolicy: 'SELF_SERVICE_INSTANT',
    });

    const created = await service.createOccupancy(
      buildingId,
      { roomId, startDate: '2026-12-01', durationMonths: 2 },
      resident,
    );

    expect(created.status).toBe(OccupancyStatus.RESERVED);
    expect(created.endDate).toBe('2027-02-01');
  });

  it('menolak pembatalan saat status sudah active dengan HTTP 422', async () => {
    const { service, em } = createService();
    em.findOne.mockResolvedValue(
      Object.assign(new OccupancyEntity(), {
        id: 'occ-1',
        buildingId,
        roomId,
        primaryUserId: resident.id,
        status: OccupancyStatus.ACTIVE,
      }),
    );

    await expect(service.cancel(buildingId, 'occ-1', resident)).rejects.toThrow(
      UnprocessableEntityException,
    );
  });

  it('menghasilkan agregasi F07 Occupancy Dashboard dengan benar', async () => {
    const { service, em } = createService();
    em.find.mockResolvedValue([
      {
        id: 'occ-1',
        roomId,
        primaryUserId: resident.id,
        status: OccupancyStatus.ACTIVE,
        startDate: '2026-12-01',
        endDate: '2027-01-01',
      },
    ]);

    const dashboard = await service.getOccupancyDashboard(buildingId);
    expect(dashboard.summary).toEqual({
      totalRooms: 1,
      occupiedRooms: 1,
      reservedRooms: 0,
      availableRooms: 0,
      underMaintenanceRooms: 0,
      occupancyRate: 100,
    });
    expect(dashboard.units[0].occupancyState).toBe('occupied');
    expect(dashboard.units[0].occupants[0].resident?.name).toBe(
      'Penghuni Demo',
    );
  });
});
