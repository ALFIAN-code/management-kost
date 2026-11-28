import {
  BadRequestException,
  ExecutionContext,
  ForbiddenException,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type {
  AuthQueryPort,
  AuthenticatedUser,
} from '../ports/query-gateway.port';
import { TenantScopeGuard } from './tenant-scope.guard';

describe('TenantScopeGuard', () => {
  const buildingA = '11111111-1111-4111-8111-111111111111';
  const buildingB = '22222222-2222-4222-8222-222222222222';

  function makeContext(
    headers: Record<string, string>,
    user: AuthenticatedUser,
    requireBuilding = true,
  ) {
    const req: {
      headers: Record<string, string>;
      user: AuthenticatedUser;
      buildingId?: string;
    } = { headers, user };

    const reflector = {
      getAllAndOverride: jest.fn((key: string) => {
        if (key === 'isPublic') return false;
        if (key === 'requireBuilding') return requireBuilding;
        return undefined;
      }),
    } as unknown as Reflector;

    const ctx = {
      getHandler: () => ({}),
      getClass: () => ({}),
      switchToHttp: () => ({
        getRequest: () => req,
      }),
    } as unknown as ExecutionContext;

    return { req, reflector, ctx };
  }

  it('mengizinkan Owner mengakses gedung mana pun', async () => {
    const owner: AuthenticatedUser = {
      id: 'u1',
      keycloakSub: 'sub-1',
      email: 'owner@kost.local',
      name: 'Owner',
      isOwner: true,
      roles: [{ roleName: 'owner', buildingId: null }],
      accessibleBuildingIds: [],
    };
    const { req, reflector, ctx } = makeContext(
      { 'x-building-id': buildingB },
      owner,
    );
    const guard = new TenantScopeGuard(reflector);

    await expect(guard.canActivate(ctx)).resolves.toBe(true);
    expect(req.buildingId).toBe(buildingB);
  });

  it('mengizinkan Admin mengakses gedung yang ditugaskan', async () => {
    const admin: AuthenticatedUser = {
      id: 'u2',
      keycloakSub: 'sub-2',
      email: 'admin@kost.local',
      name: 'Admin',
      isOwner: false,
      roles: [{ roleName: 'admin', buildingId: buildingA }],
      accessibleBuildingIds: [buildingA],
    };
    const authPort: AuthQueryPort = {
      findOrCreateFromKeycloak: jest.fn(),
      hasBuildingAccess: jest.fn().mockResolvedValue(true),
      getUserPermissions: jest.fn(),
      getUsersSummaryByIds: jest.fn(),
    };
    const { req, reflector, ctx } = makeContext(
      { 'x-building-id': buildingA },
      admin,
    );
    const guard = new TenantScopeGuard(reflector, authPort);

    await expect(guard.canActivate(ctx)).resolves.toBe(true);
    expect(req.buildingId).toBe(buildingA);
  });

  it('menolak HTTP 403 jika Admin/Resident mengakses gedung lain', async () => {
    const admin: AuthenticatedUser = {
      id: 'u2',
      keycloakSub: 'sub-2',
      email: 'admin@kost.local',
      name: 'Admin',
      isOwner: false,
      roles: [{ roleName: 'admin', buildingId: buildingA }],
      accessibleBuildingIds: [buildingA],
    };
    const authPort: AuthQueryPort = {
      findOrCreateFromKeycloak: jest.fn(),
      hasBuildingAccess: jest.fn().mockResolvedValue(false),
      getUserPermissions: jest.fn(),
      getUsersSummaryByIds: jest.fn(),
    };
    const { reflector, ctx } = makeContext(
      { 'x-building-id': buildingB },
      admin,
    );
    const guard = new TenantScopeGuard(reflector, authPort);

    await expect(guard.canActivate(ctx)).rejects.toThrow(ForbiddenException);
  });

  it('menolak HTTP 400 jika X-Building-ID kosong atau bukan UUID', async () => {
    const owner: AuthenticatedUser = {
      id: 'u1',
      keycloakSub: 'sub-1',
      email: 'owner@kost.local',
      name: 'Owner',
      isOwner: true,
      roles: [],
      accessibleBuildingIds: [],
    };
    const { reflector, ctx } = makeContext({ 'x-building-id': 'invalid' }, owner);
    const guard = new TenantScopeGuard(reflector);

    await expect(guard.canActivate(ctx)).rejects.toThrow(BadRequestException);
  });
});
