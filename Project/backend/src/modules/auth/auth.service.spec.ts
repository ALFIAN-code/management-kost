import { UnprocessableEntityException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { AuthService } from './auth.service';
import { RoleEntity } from './entities/role.entity';
import { UserProfileEntity } from './entities/user-profile.entity';
import { UserRoleEntity } from './entities/user-role.entity';
import { UserEntity } from './entities/user.entity';
import { KeycloakAdminService } from './keycloak-admin.service';

describe('AuthService', () => {
  function createService() {
    const persistChain = { flush: jest.fn().mockResolvedValue(undefined) };
    const em = {
      findOne: jest.fn(),
      find: jest.fn(),
      count: jest.fn(),
      create: jest.fn((_cls: unknown, data: Record<string, unknown>) => ({
        id: 'generated-id',
        ...data,
      })),
      persist: jest.fn().mockReturnValue(persistChain),
      flush: jest.fn().mockResolvedValue(undefined),
      removeAndFlush: jest.fn().mockResolvedValue(undefined),
    };
    const configService = {
      get: jest.fn((_k: string, def?: string) => def),
    } as unknown as ConfigService;
    const keycloakAdmin = {} as KeycloakAdminService;

    const service = new AuthService(em as never, configService, keycloakAdmin);
    return { service, em, persistChain };
  }

  it('auto-bootstrap owner untuk email BOOTSTRAP_OWNER_EMAIL saat login pertama', async () => {
    const { service, em } = createService();
    const ownerRole = Object.assign(new RoleEntity(), {
      id: 'role-owner',
      name: 'owner',
      displayName: 'Pemilik',
      isSystem: true,
    });

    em.findOne.mockImplementation(async (entity: unknown) => {
      if (entity === UserEntity) return null;
      if (entity === RoleEntity) return ownerRole;
      return null;
    });
    em.find.mockResolvedValue([]);

    const result = await service.findOrCreateFromKeycloak({
      sub: 'kc-owner-1',
      email: 'owner@kost.local',
      name: 'Pemilik Kost',
    });

    expect(result.isOwner).toBe(true);
    expect(result.roles).toEqual([{ roleName: 'owner', buildingId: null }]);
    expect(em.create).toHaveBeenCalledWith(UserProfileEntity, expect.anything());
  });

  it('menolak penghapusan role sistem bawaan dengan HTTP 422', async () => {
    const { service, em } = createService();
    em.findOne.mockResolvedValue(
      Object.assign(new RoleEntity(), {
        id: 'r1',
        name: 'owner',
        isSystem: true,
      }),
    );

    await expect(service.deleteRole('r1')).rejects.toThrow(
      UnprocessableEntityException,
    );
  });

  it('memverifikasi hasBuildingAccess dan getUserPermissions per gedung', async () => {
    const { service, em } = createService();
    const buildingA = '11111111-1111-4111-8111-111111111111';
    const buildingB = '22222222-2222-4222-8222-222222222222';
    const adminRole = Object.assign(new RoleEntity(), {
      id: 'role-admin',
      name: 'admin',
      isSystem: true,
    });

    em.find.mockImplementation(async (entity: unknown) => {
      if (entity === UserRoleEntity) {
        return [{ role: adminRole, buildingId: buildingA }];
      }
      return [{ permission: { name: 'room:read' } }];
    });

    await expect(service.hasBuildingAccess('u1', buildingA)).resolves.toBe(
      true,
    );
    await expect(service.hasBuildingAccess('u1', buildingB)).resolves.toBe(
      false,
    );
    await expect(service.getUserPermissions('u1', buildingA)).resolves.toEqual([
      'room:read',
    ]);
  });
});
