import {
  ForbiddenException,
  UnprocessableEntityException,
} from '@nestjs/common';
import { EventEmitter2 } from '@nestjs/event-emitter';
import { DOMAIN_EVENTS } from '../../gateway/events/domain-events';
import {
  type AuthQueryPort,
  type AuthenticatedUser,
  type BuildingQueryPort,
  type RoomQueryPort,
} from '../../gateway/ports/query-gateway.port';
import { OccupancyMemberEntity } from './entities/occupancy-member.entity';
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
  const otherResident: AuthenticatedUser = {
    ...resident,
    id: 'user-res-2',
    email: 'other@kost.local',
  };

  function createService(overrides?: {
    isFinanceActive?: boolean;
    minRentalMonths?: number;
    bookingPolicy?: string;
    bookingFeeMode?: string;
    physicalStatus?: string;
    capacity?: number;
    overlappingCount?: number;
    permissions?: string[];
  }) {
    const persistChain = { flush: jest.fn().mockResolvedValue(undefined) };
    const overlapping = Array.from(
      { length: overrides?.overlappingCount ?? 0 },
      (_, idx) => ({ id: `occ-${idx}` }),
    );
    const em: Record<string, jest.Mock> = {
      findOne: jest.fn(),
      find: jest.fn().mockResolvedValue(overlapping),
      findAndCount: jest.fn().mockResolvedValue([[], 0]),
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
      getUserPermissions: jest
        .fn()
        .mockResolvedValue(overrides?.permissions ?? ['room:read']),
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
        bookingFeeMode: overrides?.bookingFeeMode ?? 'FIXED_DP',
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
        capacity: overrides?.capacity ?? 1,
        physicalStatus: overrides?.physicalStatus ?? 'available',
        basePrice: '1500000.00',
        roomTypeName: 'Deluxe AC',
      }),
      listRoomsSummaryByBuilding: jest.fn().mockResolvedValue([
        {
          id: roomId,
          buildingId,
          roomNumber: 'A101',
          floor: 1,
          capacity: overrides?.capacity ?? 1,
          physicalStatus: overrides?.physicalStatus ?? 'available',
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

  it('menolak booking kamar berstatus under_maintenance dengan HTTP 422', async () => {
    const { service } = createService({ physicalStatus: 'under_maintenance' });

    await expect(
      service.createOccupancy(
        buildingId,
        { roomId, startDate: '2026-12-01', durationMonths: 1 },
        resident,
      ),
    ).rejects.toThrow(UnprocessableEntityException);
  });

  it('menolak resident pada kebijakan ADMIN_ASSIGN_ONLY dengan HTTP 403', async () => {
    const { service } = createService({ bookingPolicy: 'ADMIN_ASSIGN_ONLY' });

    await expect(
      service.createOccupancy(
        buildingId,
        { roomId, startDate: '2026-12-01', durationMonths: 1 },
        resident,
      ),
    ).rejects.toThrow(ForbiddenException);
  });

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
    const { service, em } = createService({ overlappingCount: 1, capacity: 1 });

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

  it('mengizinkan slot ke-2 pada kamar multi-bed (capacity: 2)', async () => {
    const { service, em } = createService({
      overlappingCount: 1,
      capacity: 2,
      bookingPolicy: 'SELF_SERVICE_APPROVAL',
    });

    const created = await service.createOccupancy(
      buildingId,
      { roomId, startDate: '2026-12-01', durationMonths: 1 },
      resident,
    );

    expect(created.status).toBe(OccupancyStatus.PENDING_APPROVAL);
    expect(em.create).toHaveBeenCalledWith(
      OccupancyMemberEntity,
      expect.objectContaining({ slotNumber: 2 }),
    );
  });

  it('mode Finance aktif + SELF_SERVICE_INSTANT menghasilkan pending_payment; Skenario E menghasilkan reserved', async () => {
    const withFinance = createService({
      isFinanceActive: true,
      bookingPolicy: 'SELF_SERVICE_INSTANT',
    });
    const occ1 = await withFinance.service.createOccupancy(
      buildingId,
      { roomId, startDate: '2026-12-01', durationMonths: 2 },
      resident,
    );
    expect(occ1.status).toBe(OccupancyStatus.PENDING_PAYMENT);

    const noFinance = createService({
      isFinanceActive: false,
      bookingPolicy: 'SELF_SERVICE_INSTANT',
    });
    const occ2 = await noFinance.service.createOccupancy(
      buildingId,
      { roomId, startDate: '2026-12-01', durationMonths: 2 },
      resident,
    );
    expect(occ2.status).toBe(OccupancyStatus.RESERVED);
    expect(occ2.endDate).toBe('2027-02-01');
  });

  it('transisi state machine: approve -> markPaid -> checkIn -> checkOut berjalan lengkap', async () => {
    const { service, em } = createService({ isFinanceActive: true });
    const occ = Object.assign(new OccupancyEntity(), {
      id: 'occ-1',
      buildingId,
      roomId,
      primaryUserId: resident.id,
      status: OccupancyStatus.PENDING_APPROVAL,
    });
    const member = Object.assign(new OccupancyMemberEntity(), {
      id: 'm-1',
      userId: resident.id,
    });

    em.findOne.mockImplementation(async (entity: unknown) => {
      if (entity === OccupancyEntity) return occ;
      if (entity === OccupancyMemberEntity) return member;
      return null;
    });
    em.find.mockResolvedValue([member]);

    await service.approveOccupancy(buildingId, 'occ-1');
    expect(occ.status).toBe(OccupancyStatus.PENDING_PAYMENT);

    await service.markPaid(buildingId, 'occ-1');
    expect(occ.status).toBe(OccupancyStatus.RESERVED);

    await service.checkIn(buildingId, 'occ-1');
    expect(occ.status).toBe(OccupancyStatus.ACTIVE);
    expect(member.checkInAt).toBeInstanceOf(Date);

    await service.checkOut(buildingId, 'occ-1');
    expect(occ.status).toBe(OccupancyStatus.COMPLETED);
    expect(member.checkOutAt).toBeInstanceOf(Date);
  });

  it('cancel: sukses dari reserved + emit event; tolak dari active (422) & user lain (403)', async () => {
    const { service, em, eventEmitter } = createService();
    const occ = Object.assign(new OccupancyEntity(), {
      id: 'occ-1',
      buildingId,
      roomId,
      primaryUserId: resident.id,
      status: OccupancyStatus.RESERVED,
    });
    em.findOne.mockResolvedValue(occ);

    await expect(
      service.cancel(buildingId, 'occ-1', otherResident),
    ).rejects.toThrow(ForbiddenException);

    await service.cancel(buildingId, 'occ-1', resident);
    expect(occ.status).toBe(OccupancyStatus.CANCELLED);
    expect(eventEmitter.emit).toHaveBeenCalledWith(
      DOMAIN_EVENTS.OCCUPANCY_CANCELLED,
      expect.objectContaining({ occupancyId: 'occ-1' }),
    );

    occ.status = OccupancyStatus.ACTIVE;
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

  it('listOccupancies dan listMyOccupancies menyertakan roomNumber dan residentName', async () => {
    const { service, em } = createService();
    const occRow = {
      id: 'occ-1',
      buildingId,
      roomId,
      primaryUserId: resident.id,
      startDate: '2026-12-01',
      endDate: '2027-03-01',
      status: OccupancyStatus.RESERVED,
      agreedPrice: '1500000.00',
      members: [],
    };
    em.findAndCount.mockResolvedValue([[occRow], 1]);
    em.find.mockResolvedValue([occRow]);

    const listRes = await service.listOccupancies(
      buildingId,
      { page: 1, limit: 20 },
      resident,
    );
    expect(listRes.items[0].roomNumber).toBe('A101');
    expect(listRes.items[0].residentName).toBe('Penghuni Demo');

    const myRes = await service.listMyOccupancies(resident);
    expect(myRes[0].roomNumber).toBe('A101');
    expect(myRes[0].roomTypeName).toBe('Deluxe AC');
  });
});
