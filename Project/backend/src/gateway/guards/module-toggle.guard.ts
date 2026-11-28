import {
  BadRequestException,
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Injectable,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { IS_PUBLIC_KEY } from '../../common/decorators/public.decorator';
import { REQUIRE_MODULE_KEY } from '../../common/decorators/require-module.decorator';
import type { OptionalModuleKey } from '../ports/query-gateway.port';
import { ModuleRegistryService } from '../services/module-registry.service';

@Injectable()
export class ModuleToggleGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    private readonly moduleRegistry: ModuleRegistryService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const isPublic = this.reflector.getAllAndOverride<boolean>(IS_PUBLIC_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (isPublic) {
      return true;
    }

    const moduleKey = this.reflector.getAllAndOverride<OptionalModuleKey>(
      REQUIRE_MODULE_KEY,
      [context.getHandler(), context.getClass()],
    );
    if (!moduleKey) {
      return true;
    }

    const request = context.switchToHttp().getRequest<{ buildingId?: string }>();
    const buildingId = request.buildingId;
    if (!buildingId) {
      throw new BadRequestException(
        'Konteks gedung (X-Building-ID) diperlukan untuk mengakses modul ini',
      );
    }

    const active = await this.moduleRegistry.isModuleActive(
      buildingId,
      moduleKey,
    );
    if (!active) {
      throw new ForbiddenException(
        `Modul ${moduleKey} tidak aktif untuk gedung ini`,
      );
    }

    return true;
  }
}
