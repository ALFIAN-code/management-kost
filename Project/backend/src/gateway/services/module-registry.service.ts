import { Inject, Injectable, Optional } from '@nestjs/common';
import {
  BUILDING_QUERY_PORT,
  type BuildingQueryPort,
  type OptionalModuleKey,
} from '../ports/query-gateway.port';

@Injectable()
export class ModuleRegistryService {
  constructor(
    @Optional()
    @Inject(BUILDING_QUERY_PORT)
    private readonly buildingQueryPort?: BuildingQueryPort,
  ) {}

  async isModuleActive(
    buildingId: string,
    moduleKey: OptionalModuleKey,
  ): Promise<boolean> {
    if (!this.buildingQueryPort) {
      return false;
    }
    const flags = await this.buildingQueryPort.getModuleFlags(buildingId);
    if (!flags) {
      return false;
    }
    return Boolean(flags[moduleKey]);
  }
}
