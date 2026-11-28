import { SetMetadata } from '@nestjs/common';
import type { OptionalModuleKey } from '../../gateway/ports/query-gateway.port';

export const REQUIRE_MODULE_KEY = 'requireModule';
export const RequireModule = (moduleKey: OptionalModuleKey) =>
  SetMetadata(REQUIRE_MODULE_KEY, moduleKey);
