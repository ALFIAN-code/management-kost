import { Global, Module } from '@nestjs/common';
import { JwtAuthGuard } from './guards/jwt-auth.guard';
import { ModuleToggleGuard } from './guards/module-toggle.guard';
import { PermissionGuard } from './guards/permission.guard';
import { TenantScopeGuard } from './guards/tenant-scope.guard';
import { ModuleRegistryService } from './services/module-registry.service';

@Global()
@Module({
  providers: [
    ModuleRegistryService,
    JwtAuthGuard,
    TenantScopeGuard,
    ModuleToggleGuard,
    PermissionGuard,
  ],
  exports: [
    ModuleRegistryService,
    JwtAuthGuard,
    TenantScopeGuard,
    ModuleToggleGuard,
    PermissionGuard,
  ],
})
export class GatewayModule {}
