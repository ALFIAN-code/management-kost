import { ExecutionContext, ForbiddenException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { ModuleRegistryService } from '../services/module-registry.service';
import { ModuleToggleGuard } from './module-toggle.guard';

describe('ModuleToggleGuard', () => {
  const buildingId = '11111111-1111-4111-8111-111111111111';

  function makeContext(moduleKey?: string) {
    const reflector = {
      getAllAndOverride: jest.fn((key: string) => {
        if (key === 'isPublic') return false;
        if (key === 'requireModule') return moduleKey;
        return undefined;
      }),
    } as unknown as Reflector;

    const ctx = {
      getHandler: () => ({}),
      getClass: () => ({}),
      switchToHttp: () => ({
        getRequest: () => ({ buildingId }),
      }),
    } as unknown as ExecutionContext;

    return { reflector, ctx };
  }

  it('lolos ketika modul opsional aktif pada gedung', async () => {
    const registry = {
      isModuleActive: jest.fn().mockResolvedValue(true),
    } as unknown as ModuleRegistryService;
    const { reflector, ctx } = makeContext('finance');
    const guard = new ModuleToggleGuard(reflector, registry);

    await expect(guard.canActivate(ctx)).resolves.toBe(true);
  });

  it('menolak HTTP 403 ketika modul opsional nonaktif pada gedung', async () => {
    const registry = {
      isModuleActive: jest.fn().mockResolvedValue(false),
    } as unknown as ModuleRegistryService;
    const { reflector, ctx } = makeContext('finance');
    const guard = new ModuleToggleGuard(reflector, registry);

    await expect(guard.canActivate(ctx)).rejects.toThrow(ForbiddenException);
  });
});
