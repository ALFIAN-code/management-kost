import {
  ForbiddenException,
  NotFoundException,
  UnprocessableEntityException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type {
  AuthenticatedUser,
  BuildingQueryPort,
} from '../../gateway/ports/query-gateway.port';
import { AuthService } from './auth.service';
import { PermissionEntity } from './entities/permission.entity';
import { RolePermissionEntity } from './entities/role-permission.entity';
import { RoleEntity } from './entities/role.entity';
import { UserProfileEntity } from './entities/user-profile.entity';
import { UserRoleEntity } from './entities/user-role.entity';
import { UserEntity } from './entities/user.entity';
import { KeycloakAdminService } from './keycloak-admin.service';

describe('AuthService', () => {
  const buildingA = '11111111-1111-4111-8111-111111111111';
  const ownerActor: AuthenticatedUser = {
    id: 'u-owner',
    keycloakSub: 'kc-owner',
    email: 'owner@kost.local',
    name: 'Owner',
    isOwner: true,
    roles: [{ roleName: 'owner', buildingId: null }],
    accessibleBuildingIds: [],
  };
  const adminActor: AuthenticatedUser = {
    id: 'u-admin',
    keycloakSub: 'kc-admin',
    email: 'admin@kost.local',
    name: 'Admin',
    isOwner: false,
    roles: [{ roleName: 'admin', buildingId: buildingA }],
    accessibleBuildingIds: [buildingA],
  };

  function createService(buildingExists = true) {
    const persistChain = { flush: jest.fn().mockResolvedValue(undefined) };
    const em: Record<string, jest.Mock> = {
      findOne: jest.fn(),
      find: jest.fn(),
      count: jest.fn(),
      create: jest.fn((_cls: unknown, data: Record<string, unknown>) => ({
        id: 'generated-id',
        ...data,
      })),
      persist: jest.fn().mockReturnValue(persistChain),
      remove: jest.fn(),
      flush: jest.fn().mockResolvedValue(undefined),
      removeAndFlush: jest.fn().mockResolvedValue(undefined),
    };
    const configService = {
      get: jest.fn((_k: string, def?: string) => def),
    } as unknown as ConfigService;
    const keycloakAdmin = {
      createUser: jest.fn().mockResolvedValue('kc-staff-sub-1'),
    } as unknown as KeycloakAdminService;
    const buildingPort: BuildingQueryPort = {
      getModuleFlags: jest.fn(),
      buildingExists: jest.fn().mockResolvedValue(buildingExists),
      getBuildingPolicy: jest.fn(),
    };

    const service = new AuthService(
      em as never,
      configService,
      keycloakAdmin,
      buildingPort,
    );
    return { service, em, keycloakAdmin, buildingPort };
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

  it('auto-assign role resident saat event occupancy.created diterima (idempoten)', async () => {
    const { service, em } = createService();
    const user = Object.assign(new UserEntity(), { id: 'u-res' });
    const residentRole = Object.assign(new RoleEntity(), {
      id: 'r-res',
      name: 'resident',
    });

    em.findOne.mockImplementation(async (entity: unknown) => {
      if (entity === UserEntity) return user;
      if (entity === UserRoleEntity) return null;
      if (entity === RoleEntity) return residentRole;
      return null;
    });

    await service.handleOccupancyCreated({
      primaryUserId: 'u-res',
      buildingId: buildingA,
    });

    expect(em.create).toHaveBeenCalledWith(UserRoleEntity, {
      user,
      role: residentRole,
      buildingId: buildingA,
    });

    // Idempoten ketika role pada gedung sudah ada
    em.create.mockClear();
    em.findOne.mockImplementation(async (entity: unknown) => {
      if (entity === UserEntity) return user;
      if (entity === UserRoleEntity) return { id: 'existing-ur' };
      return null;
    });
    await service.handleOccupancyCreated({
      primaryUserId: 'u-res',
      buildingId: buildingA,
    });
    expect(em.create).not.toHaveBeenCalled();
  });

  it('memperbarui profil pengguna dan biodata', async () => {
    const { service, em } = createService();
    const user = Object.assign(new UserEntity(), {
      id: 'u-1',
      name: 'Lama',
      email: 'u1@kost.local',
    });
    const profile = Object.assign(new UserProfileEntity(), { user });
    em.findOne.mockImplementation(async (entity: unknown) => {
      if (entity === UserEntity) return user;
      if (entity === UserProfileEntity) return profile;
      return null;
    });

    const updated = await service.updateProfile('u-1', {
      name: 'Baru',
      phone: '0812345',
      nikKtp: '35780101',
    });

    expect(updated.name).toBe('Baru');
    expect(updated.phone).toBe('0812345');
    expect(updated.profile.nikKtp).toBe('35780101');
  });

  it('createRole sukses dan menolak nama duplikat / permission tidak valid (422)', async () => {
    const { service, em } = createService();
    const perm = Object.assign(new PermissionEntity(), {
      id: 'perm-1',
      name: 'room:read',
      module: 'room',
    });

    em.findOne.mockResolvedValue(null);
    em.find.mockResolvedValue([perm]);

    const created = await service.createRole({
      name: 'security_guard',
      displayName: 'Petugas Keamanan',
      permissionIds: ['perm-1'],
    });
    expect(created.name).toBe('security_guard');
    expect(em.create).toHaveBeenCalledWith(
      RolePermissionEntity,
      expect.anything(),
    );

    em.findOne.mockResolvedValue({ id: 'existing-role' });
    await expect(
      service.createRole({
        name: 'security_guard',
        displayName: 'Dup',
        permissionIds: [],
      }),
    ).rejects.toThrow(UnprocessableEntityException);

    em.findOne.mockResolvedValue(null);
    em.find.mockResolvedValue([]);
    await expect(
      service.createRole({
        name: 'new_role',
        displayName: 'New',
        permissionIds: ['missing-perm'],
      }),
    ).rejects.toThrow(UnprocessableEntityException);
  });

  it('updateRole melarang ubah nama system role (422) & deleteRole izinkan hapus custom role', async () => {
    const { service, em } = createService();
    const sysRole = Object.assign(new RoleEntity(), {
      id: 'r-sys',
      name: 'admin',
      displayName: 'Pengelola',
      isSystem: true,
    });
    em.findOne.mockResolvedValue(sysRole);

    await expect(
      service.updateRole('r-sys', { name: 'renamed' }),
    ).rejects.toThrow(UnprocessableEntityException);

    await expect(service.deleteRole('r-sys')).rejects.toThrow(
      UnprocessableEntityException,
    );

    const customRole = Object.assign(new RoleEntity(), {
      id: 'r-custom',
      name: 'security_guard',
      isSystem: false,
    });
    em.findOne.mockResolvedValue(customRole);
    await expect(service.deleteRole('r-custom')).resolves.toEqual({
      deleted: true,
    });
  });

  it('assignRole menolak non-owner untuk role global (403) dan gedung tidak ditemukan (404)', async () => {
    const { service, em } = createService(false);
    em.findOne.mockImplementation(async (entity: unknown) => {
      if (entity === UserEntity) return { id: 'u-2' };
      if (entity === RoleEntity) return { id: 'r-1', name: 'admin' };
      return null;
    });

    await expect(
      service.assignRole('u-2', { roleId: 'r-1', buildingId: null }, adminActor),
    ).rejects.toThrow(ForbiddenException);

    await expect(
      service.assignRole(
        'u-2',
        { roleId: 'r-1', buildingId: buildingA },
        ownerActor,
      ),
    ).rejects.toThrow(NotFoundException);
  });

  it('revokeRole menolak pencabutan owner terakhir sistem (422)', async () => {
    const { service, em } = createService();
    em.findOne.mockResolvedValue({
      id: 'ur-owner',
      buildingId: null,
      role: { id: 'r-owner', name: 'owner' },
    });
    em.count.mockResolvedValue(1);

    await expect(service.revokeRole('u-owner', 'ur-owner')).rejects.toThrow(
      UnprocessableEntityException,
    );
  });

  it('createStaff mendaftarkan user ke Keycloak Admin dan menolak email duplikat (422)', async () => {
    const { service, em, keycloakAdmin } = createService(true);
    em.findOne.mockImplementation(async (entity: unknown) => {
      if (entity === UserEntity) return null;
      if (entity === RoleEntity) {
        return { id: 'r-admin', name: 'admin', displayName: 'Pengelola' };
      }
      return null;
    });

    const res = await service.createStaff(
      {
        name: 'Staf Baru',
        email: 'staf@kost.local',
        password: 'Password123!',
        roleId: 'r-admin',
        buildingId: buildingA,
      },
      ownerActor,
    );

    expect(keycloakAdmin.createUser).toHaveBeenCalled();
    expect(res.keycloakSub).toBe('kc-staff-sub-1');

    em.findOne.mockResolvedValue({ id: 'existing-user' });
    await expect(
      service.createStaff(
        {
          name: 'Dup',
          email: 'staf@kost.local',
          password: 'Password123!',
          roleId: 'r-admin',
        },
        ownerActor,
      ),
    ).rejects.toThrow(UnprocessableEntityException);
  });

  it('memverifikasi hasBuildingAccess dan getUserPermissions per gedung', async () => {
    const { service, em } = createService();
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
