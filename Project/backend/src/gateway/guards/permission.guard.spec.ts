import { ExecutionContext, ForbiddenException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type {
  AuthQueryPort,
  AuthenticatedUser,
} from '../ports/query-gateway.port';
import { PermissionGuard } from './permission.guard';

describe('PermissionGuard', () => {
  const buildingId = '11111111-1111-4111-8111-111111111111';

  function makeContext(options: {
    isPublic?: boolean;
    required?: string[];
    user?: AuthenticatedUser;
  }) {
    const reflector = {
      getAllAndOverride: jest.fn((key: string) => {
        if (key === 'isPublic') return options.isPublic ?? false;
        if (key === 'requirePermissions') return options.required;
        return undefined;
      }),
    } as unknown as Reflector;

    const ctx = {
      getHandler: () => ({}),
      getClass: () => ({}),
      switchToHttp: () => ({
        getRequest: () => ({
          user: options.user,
          buildingId,
        }),
      }),
    } as unknown as ExecutionContext;

    return { reflector, ctx };
  }

  const adminUser: AuthenticatedUser = {
    id: 'u-admin',
    keycloakSub: 'sub-admin',
    email: 'admin@kost.local',
    name: 'Admin',
    isOwner: false,
    roles: [{ roleName: 'admin', buildingId }],
    accessibleBuildingIds: [buildingId],
  };

  it('lolos otomatis pada rute @Public()', async () => {
    const { reflector, ctx } = makeContext({
      isPublic: true,
      required: ['room:write'],
    });
    const guard = new PermissionGuard(reflector);

    await expect(guard.canActivate(ctx)).resolves.toBe(true);
  });

  it('lolos ketika rute tidak mendefinisikan @RequirePermissions', async () => {
    const { reflector, ctx } = makeContext({ user: adminUser });
    const guard = new PermissionGuard(reflector);

    await expect(guard.canActivate(ctx)).resolves.toBe(true);
  });

  it('mengizinkan Owner melewati pengecekan izin apa pun', async () => {
    const owner: AuthenticatedUser = {
      ...adminUser,
      id: 'u-owner',
      isOwner: true,
    };
    const { reflector, ctx } = makeContext({
      required: ['rbac:write', 'building:write'],
      user: owner,
    });
    const guard = new PermissionGuard(reflector);

    await expect(guard.canActivate(ctx)).resolves.toBe(true);
  });

  it('mengizinkan non-owner yang memiliki seluruh izin yang disyaratkan', async () => {
    const authPort: AuthQueryPort = {
      findOrCreateFromKeycloak: jest.fn(),
      hasBuildingAccess: jest.fn(),
      getUserPermissions: jest
        .fn()
        .mockResolvedValue(['room:read', 'room:write']),
      getUsersSummaryByIds: jest.fn(),
    };
    const { reflector, ctx } = makeContext({
      required: ['room:read', 'room:write'],
      user: adminUser,
    });
    const guard = new PermissionGuard(reflector, authPort);

    await expect(guard.canActivate(ctx)).resolves.toBe(true);
  });

  it('menolak HTTP 403 ketika non-owner kekurangan izin', async () => {
    const authPort: AuthQueryPort = {
      findOrCreateFromKeycloak: jest.fn(),
      hasBuildingAccess: jest.fn(),
      getUserPermissions: jest.fn().mockResolvedValue(['room:read']),
      getUsersSummaryByIds: jest.fn(),
    };
    const { reflector, ctx } = makeContext({
      required: ['room:read', 'room:delete'],
      user: adminUser,
    });
    const guard = new PermissionGuard(reflector, authPort);

    await expect(guard.canActivate(ctx)).rejects.toThrow(ForbiddenException);
  });
});
