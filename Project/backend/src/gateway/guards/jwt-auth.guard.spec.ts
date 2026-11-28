import { ExecutionContext, UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Reflector } from '@nestjs/core';
import type {
  AuthQueryPort,
  AuthenticatedUser,
} from '../ports/query-gateway.port';
import { JwtAuthGuard } from './jwt-auth.guard';

describe('JwtAuthGuard', () => {
  function makeContext(options: {
    isPublic?: boolean;
    authorization?: string;
  }) {
    const req: {
      headers: Record<string, string | undefined>;
      user?: AuthenticatedUser;
    } = {
      headers: {
        authorization: options.authorization,
      },
    };

    const reflector = {
      getAllAndOverride: jest.fn((key: string) =>
        key === 'isPublic' ? (options.isPublic ?? false) : undefined,
      ),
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

  const configService = {
    get: jest.fn(() => undefined),
  } as unknown as ConfigService;

  it('lolos pada endpoint bertanda @Public() tanpa token', async () => {
    const { reflector, ctx } = makeContext({ isPublic: true });
    const guard = new JwtAuthGuard(reflector, configService);

    await expect(guard.canActivate(ctx)).resolves.toBe(true);
  });

  it('menolak HTTP 401 ketika header Authorization hilang atau bukan Bearer', async () => {
    const { reflector, ctx } = makeContext({ authorization: 'Basic abc' });
    const guard = new JwtAuthGuard(reflector, configService);

    await expect(guard.canActivate(ctx)).rejects.toThrow(UnauthorizedException);
  });

  it('memverifikasi token dan menempelkan user ke request.user', async () => {
    const provisionedUser: AuthenticatedUser = {
      id: 'u-1',
      keycloakSub: 'kc-sub-1',
      email: 'owner@kost.local',
      name: 'Owner',
      isOwner: true,
      roles: [{ roleName: 'owner', buildingId: null }],
      accessibleBuildingIds: [],
    };
    const authPort: AuthQueryPort = {
      findOrCreateFromKeycloak: jest.fn().mockResolvedValue(provisionedUser),
      hasBuildingAccess: jest.fn(),
      getUserPermissions: jest.fn(),
      getUsersSummaryByIds: jest.fn(),
    };

    const { req, reflector, ctx } = makeContext({
      authorization: 'Bearer valid.jwt.token',
    });
    const guard = new JwtAuthGuard(reflector, configService, authPort);
    jest
      .spyOn(
        guard as unknown as {
          verifyToken: (t: string) => Promise<{ sub: string; email: string }>;
        },
        'verifyToken',
      )
      .mockResolvedValue({ sub: 'kc-sub-1', email: 'owner@kost.local' });

    await expect(guard.canActivate(ctx)).resolves.toBe(true);
    expect(authPort.findOrCreateFromKeycloak).toHaveBeenCalledWith({
      sub: 'kc-sub-1',
      email: 'owner@kost.local',
    });
    expect(req.user).toEqual(provisionedUser);
  });
});
