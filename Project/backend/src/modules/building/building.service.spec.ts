import { UnprocessableEntityException } from '@nestjs/common';
import { BuildingService } from './building.service';
import { BuildingSettingEntity } from './entities/building-setting.entity';
import { BuildingEntity } from './entities/building.entity';

describe('BuildingService', () => {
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

  it('menolak kode gedung duplikat dengan HTTP 422', async () => {
    const { service, em } = createService();
    em.findOne.mockResolvedValue({ id: 'existing' });

    await expect(
      service.createBuilding({
        code: 'GDG-A',
        name: 'Duplikat',
        address: 'Alamat',
      }),
    ).rejects.toThrow(UnprocessableEntityException);
  });

  it('mengembalikan 6 flag modul opsional pada getModuleFlags', async () => {
    const { service, em } = createService();
    em.findOne.mockResolvedValue({
      isFinanceActive: false,
      isMaintenanceActive: true,
      isInventoryActive: true,
      isGuestActive: false,
      isNotificationActive: false,
      isAiActive: true,
    });

    const flags = await service.getModuleFlags('b-1');
    expect(flags).toEqual({
      finance: false,
      maintenance: true,
      inventory: true,
      guest: false,
      notification: false,
      ai: true,
    });
  });
});
