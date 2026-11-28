import { EntityManager } from '@mikro-orm/postgresql';
import { Injectable } from '@nestjs/common';
import type {
  BuildingQueryPort,
  ModuleFlags,
} from '../../gateway/ports/query-gateway.port';
import { BuildingSettingEntity } from './entities/building-setting.entity';

@Injectable()
export class BuildingService implements BuildingQueryPort {
  constructor(private readonly em: EntityManager) {}

  async getModuleFlags(buildingId: string): Promise<ModuleFlags | null> {
    const setting = await this.em.findOne(BuildingSettingEntity, {
      building: buildingId,
    });

    if (!setting) {
      return null;
    }

    return {
      finance: setting.isFinanceActive,
      maintenance: setting.isMaintenanceActive,
      inventory: setting.isInventoryActive,
      guest: setting.isGuestActive,
      notification: setting.isNotificationActive,
      ai: setting.isAiActive,
    };
  }
}
