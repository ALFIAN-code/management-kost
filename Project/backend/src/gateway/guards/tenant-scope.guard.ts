import {
  BadRequestException,
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Inject,
  Injectable,
  Optional,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { IS_PUBLIC_KEY } from '../../common/decorators/public.decorator';
import { REQUIRE_BUILDING_KEY } from '../../common/decorators/require-building.decorator';
import { REQUIRE_MODULE_KEY } from '../../common/decorators/require-module.decorator';
import {
  AUTH_QUERY_PORT,
  type AuthQueryPort,
  type AuthenticatedUser,
} from '../ports/query-gateway.port';

const UUID_REGEX =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

@Injectable()
export class TenantScopeGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    @Optional()
    @Inject(AUTH_QUERY_PORT)
    private readonly authQueryPort?: AuthQueryPort,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const isPublic = this.reflector.getAllAndOverride<boolean>(IS_PUBLIC_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (isPublic) {
      return true;
    }

    const requireBuilding = this.reflector.getAllAndOverride<boolean>(
      REQUIRE_BUILDING_KEY,
      [context.getHandler(), context.getClass()],
    );
    const requireModule = this.reflector.getAllAndOverride<string>(
      REQUIRE_MODULE_KEY,
      [context.getHandler(), context.getClass()],
    );

    if (!requireBuilding && !requireModule) {
      return true;
    }

    const request = context.switchToHttp().getRequest<{
      headers: Record<string, string | string[] | undefined>;
      user?: AuthenticatedUser;
      buildingId?: string;
    }>();

    const rawHeader = request.headers['x-building-id'];
    const buildingId = Array.isArray(rawHeader) ? rawHeader[0] : rawHeader;

    if (!buildingId || !UUID_REGEX.test(buildingId)) {
      throw new BadRequestException(
        'Header X-Building-ID wajib diisi dengan UUID gedung yang valid',
      );
    }

    const user = request.user;
    if (!user) {
      throw new ForbiddenException('Konteks pengguna tidak ditemukan');
    }

    if (user.isOwner) {
      request.buildingId = buildingId;
      return true;
    }

    const hasAccess = this.authQueryPort
      ? await this.authQueryPort.hasBuildingAccess(user.id, buildingId)
      : user.accessibleBuildingIds.includes(buildingId);

    if (!hasAccess) {
      throw new ForbiddenException(
        'Anda tidak memiliki akses ke gedung pada X-Building-ID tersebut',
      );
    }

    request.buildingId = buildingId;
    return true;
  }
}
