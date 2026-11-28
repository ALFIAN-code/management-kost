import {
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Inject,
  Injectable,
  Optional,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { IS_PUBLIC_KEY } from '../../common/decorators/public.decorator';
import { REQUIRE_PERMISSIONS_KEY } from '../../common/decorators/require-permissions.decorator';
import {
  AUTH_QUERY_PORT,
  type AuthQueryPort,
  type AuthenticatedUser,
} from '../ports/query-gateway.port';

@Injectable()
export class PermissionGuard implements CanActivate {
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

    const required = this.reflector.getAllAndOverride<string[]>(
      REQUIRE_PERMISSIONS_KEY,
      [context.getHandler(), context.getClass()],
    );
    if (!required || required.length === 0) {
      return true;
    }

    const request = context.switchToHttp().getRequest<{
      user?: AuthenticatedUser;
      buildingId?: string;
    }>();
    const user = request.user;
    if (!user) {
      throw new ForbiddenException('Konteks pengguna tidak ditemukan');
    }

    if (user.isOwner) {
      return true;
    }

    if (!this.authQueryPort) {
      throw new ForbiddenException('Layanan otorisasi belum tersedia');
    }

    const permissions = await this.authQueryPort.getUserPermissions(
      user.id,
      request.buildingId,
    );
    const missing = required.filter((perm) => !permissions.includes(perm));
    if (missing.length > 0) {
      throw new ForbiddenException(
        `Akses ditolak: izin [${missing.join(', ')}] diperlukan`,
      );
    }

    return true;
  }
}
