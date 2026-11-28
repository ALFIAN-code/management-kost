import {
  ForbiddenException,
  NotFoundException,
  UnprocessableEntityException,
} from '@nestjs/common';
import type { AuthenticatedUser } from '../../gateway/ports/query-gateway.port';
import { BuildingService } from './building.service';
import {
  BookingPolicy,
  BuildingSettingEntity,
} from './entities/building-setting.entity';
import { BuildingEntity } from './entities/building.entity';

describe('BuildingService', () => {
  const buildingA = '11111111-1111-4111-8111-111111111111';
  const buildingB = '22222222-2222-4222-8222-222222222222';

  const ownerUser: AuthenticatedUser = {
    id: 'u-owner',
    keycloakSub: 'sub-owner',
    email: 'owner@kost.local',
    name: 'Owner',
    isOwner: true,
    roles: [{ roleName: 'owner', buildingId: null }],
    accessibleBuildingIds: [],
  };
  const adminUser: AuthenticatedUser = {
    id: 'u-admin',
    keycloakSub: 'sub-admin',
    email: 'admin@kost.local',
    name: 'Admin',
    isOwner: false,
    roles: [{ roleName: 'admin', buildingId: buildingA }],
    accessibleBuildingIds: [buildingA],
  };

  function createService() {
    const persistChain = { flush: jest.fn().mockResolvedValue(undefined) };
    const em: Record<string, jest.Mock> = {
      findOne: jest.fn(),
      find: jest.fn(),
      count: jest.fn(),
      create: jest.fn((_cls: unknown, data: Record<string, unknown>) => ({
        id: 'b-1',
        ...data,
      })),
      persist: jest.fn().mockReturnValue(persistChain),
      flush: jest.fn().mockResolvedValue(undefined),
      removeAndFlush: jest.fn().mockResolvedValue(undefined),
      transactional: jest.fn(async (cb: (tx: unknown) => Promise<unknown>) =>
        cb(em),
      ),
    };
    return { service: new BuildingService(em as never), em };
  }

  it('membuat gedung baru beserta building_settings default dalam transaksi', async () => {
    const { service, em } = createService();
    em.findOne.mockResolvedValue(null);

    const res = await service.createBuilding({
      code: 'GDG-A',
      name: 'Kost Melati',
      address: 'Jl. Mawar No. 1',
    });

    expect(res.code).toBe('GDG-A');
    expect(em.create).toHaveBeenCalledWith(BuildingEntity, expect.anything());
    expect(em.create).toHaveBeenCalledWith(
      BuildingSettingEntity,
      expect.anything(),
    );
  });

  it('menolak kode gedung duplikat saat create & update dengan HTTP 422', async () => {
    const { service, em } = createService();
    em.findOne.mockResolvedValue({ id: 'existing' });

    await expect(
      service.createBuilding({
        code: 'GDG-A',
        name: 'Duplikat',
        address: 'Alamat',
      }),
    ).rejects.toThrow(UnprocessableEntityException);

    em.findOne
      .mockResolvedValueOnce({ id: buildingA, code: 'GDG-A' })
      .mockResolvedValueOnce({ id: buildingB, code: 'GDG-B' });

    await expect(
      service.updateBuilding(buildingA, { code: 'GDG-B' }),
    ).rejects.toThrow(UnprocessableEntityException);
  });

  it('listBuildings menyaring gedung berdasarkan akses Owner vs non-owner', async () => {
    const { service, em } = createService();
    em.find.mockResolvedValue([{ id: buildingA }]);

    await service.listBuildings(ownerUser);
    expect(em.find).toHaveBeenCalledWith(BuildingEntity, {}, expect.anything());

    await service.listBuildings(adminUser);
    expect(em.find).toHaveBeenCalledWith(
      BuildingEntity,
      { id: { $in: [buildingA] } },
      expect.anything(),
    );
  });

  it('getBuildingById menolak non-owner tanpa akses (403) dan melempar 404 bila hilang', async () => {
    const { service, em } = createService();

    await expect(
      service.getBuildingById(buildingB, adminUser),
    ).rejects.toThrow(ForbiddenException);

    em.findOne.mockResolvedValue(null);
    await expect(
      service.getBuildingById(buildingB, ownerUser),
    ).rejects.toThrow(NotFoundException);
  });

  it('mengembalikan 6 flag modul, getBuildingPolicy, dan memperbarui settings', async () => {
    const { service, em } = createService();
    const setting = Object.assign(new BuildingSettingEntity(), {
      id: 'set-1',
      bookingPolicy: BookingPolicy.SELF_SERVICE_APPROVAL,
      minRentalMonths: 3,
      isFinanceActive: false,
      isMaintenanceActive: true,
      isInventoryActive: true,
      isGuestActive: false,
      isNotificationActive: false,
      isAiActive: true,
    });
    em.findOne.mockResolvedValue(setting);

    const flags = await service.getModuleFlags(buildingA);
    expect(flags).toEqual({
      finance: false,
      maintenance: true,
      inventory: true,
      guest: false,
      notification: false,
      ai: true,
    });

    const policy = await service.getBuildingPolicy(buildingA);
    expect(policy?.minRentalMonths).toBe(3);

    const updated = await service.updateSettings(buildingA, {
      minRentalMonths: 6,
      isFinanceActive: true,
    });
    expect(updated.minRentalMonths).toBe(6);
    expect(updated.isFinanceActive).toBe(true);
  });

  it('handleRoomCountChanged menyinkronkan totalRooms dan deleteBuilding menghapus gedung', async () => {
    const { service, em } = createService();
    const building = Object.assign(new BuildingEntity(), {
      id: buildingA,
      totalRooms: 0,
    });
    em.findOne.mockResolvedValue(building);

    await service.handleRoomCountChanged({
      buildingId: buildingA,
      totalRooms: 8,
    });
    expect(building.totalRooms).toBe(8);

    await expect(service.deleteBuilding(buildingA)).resolves.toEqual({
      deleted: true,
    });
  });
});
