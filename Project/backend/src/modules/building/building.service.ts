import { EntityManager } from '@mikro-orm/postgresql';
import {
  ForbiddenException,
  Injectable,
  NotFoundException,
  UnprocessableEntityException,
} from '@nestjs/common';
import { OnEvent } from '@nestjs/event-emitter';
import { DOMAIN_EVENTS } from '../../gateway/events/domain-events';
import type {
  AuthenticatedUser,
  BuildingPolicySummary,
  BuildingQueryPort,
  ModuleFlags,
} from '../../gateway/ports/query-gateway.port';
import { CreateBuildingDto } from './dto/create-building.dto';
import { UpdateBuildingSettingsDto } from './dto/update-building-settings.dto';
import { UpdateBuildingDto } from './dto/update-building.dto';
import { BuildingSettingEntity } from './entities/building-setting.entity';
import { BuildingEntity } from './entities/building.entity';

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

  async buildingExists(buildingId: string): Promise<boolean> {
    const count = await this.em.count(BuildingEntity, { id: buildingId });
    return count > 0;
  }

  async getBuildingPolicy(
    buildingId: string,
  ): Promise<BuildingPolicySummary | null> {
    const setting = await this.em.findOne(BuildingSettingEntity, {
      building: buildingId,
    });
    if (!setting) {
      return null;
    }

    return {
      buildingId,
      bookingPolicy: setting.bookingPolicy,
      minRentalMonths: setting.minRentalMonths,
      bookingFeeMode: setting.bookingFeeMode,
      dpAmount: setting.dpAmount,
      dpExpiryHours: setting.dpExpiryHours,
      settlementLeadDays: setting.settlementLeadDays,
      cancellationGraceDays: setting.cancellationGraceDays,
      cancellationFeeType: setting.cancellationFeeType,
      cancellationFeeValue: setting.cancellationFeeValue,
      lateCancellationPolicy: setting.lateCancellationPolicy,
      isFinanceActive: setting.isFinanceActive,
    };
  }

  @OnEvent(DOMAIN_EVENTS.ROOM_COUNT_CHANGED)
  async handleRoomCountChanged(payload: {
    buildingId: string;
    totalRooms: number;
  }): Promise<void> {
    const building = await this.em.findOne(BuildingEntity, {
      id: payload.buildingId,
    });
    if (!building) {
      return;
    }
    building.totalRooms = payload.totalRooms;
    await this.em.flush();
  }

  async listBuildings(user: AuthenticatedUser) {
    if (user.isOwner) {
      return this.em.find(BuildingEntity, {}, { orderBy: { name: 'ASC' } });
    }
    if (user.accessibleBuildingIds.length === 0) {
      return [];
    }
    return this.em.find(
      BuildingEntity,
      { id: { $in: user.accessibleBuildingIds } },
      { orderBy: { name: 'ASC' } },
    );
  }

  async listPublicCatalog() {
    const buildings = await this.em.find(
      BuildingEntity,
      {},
      { orderBy: { name: 'ASC' } },
    );
    const settings = await this.em.find(BuildingSettingEntity, {});
    const settingMap = new Map(settings.map((s) => [s.building.id, s]));

    return buildings.map((b) => {
      const s = settingMap.get(b.id);
      return {
        id: b.id,
        code: b.code,
        name: b.name,
        address: b.address,
        totalRooms: b.totalRooms,
        policy: s
          ? {
              bookingPolicy: s.bookingPolicy,
              minRentalMonths: s.minRentalMonths,
              bookingFeeMode: s.bookingFeeMode,
              dpAmount: s.dpAmount,
              isFinanceActive: s.isFinanceActive,
            }
          : null,
      };
    });
  }

  async getBuildingById(
    id: string,
    user: AuthenticatedUser,
  ): Promise<{
    id: string;
    code: string;
    name: string;
    address: string;
    totalRooms: number;
    createdAt: Date;
    updatedAt: Date;
    settings: BuildingSettingEntity | null;
  }> {
    if (!user.isOwner && !user.accessibleBuildingIds.includes(id)) {
      throw new ForbiddenException('Anda tidak memiliki akses ke gedung ini');
    }
    const building = await this.em.findOne(BuildingEntity, { id });
    if (!building) {
      throw new NotFoundException('Gedung tidak ditemukan');
    }
    const settings = await this.em.findOne(BuildingSettingEntity, {
      building: id,
    });
    return {
      id: building.id,
      code: building.code,
      name: building.name,
      address: building.address,
      totalRooms: building.totalRooms,
      createdAt: building.createdAt,
      updatedAt: building.updatedAt,
      settings,
    };
  }

  async createBuilding(dto: CreateBuildingDto) {
    const existing = await this.em.findOne(BuildingEntity, { code: dto.code });
    if (existing) {
      throw new UnprocessableEntityException({
        message: 'Validasi gagal',
        errors: { code: ['Kode gedung sudah digunakan'] },
      });
    }

    return this.em.transactional(async (tx) => {
      const building = tx.create(BuildingEntity, {
        code: dto.code,
        name: dto.name,
        address: dto.address,
        totalRooms: 0,
      });
      const settings = tx.create(BuildingSettingEntity, { building });
      await tx.persist([building, settings]).flush();
      return { ...building, settings };
    });
  }

  async updateBuilding(id: string, dto: UpdateBuildingDto) {
    const building = await this.em.findOne(BuildingEntity, { id });
    if (!building) {
      throw new NotFoundException('Gedung tidak ditemukan');
    }

    if (dto.code !== undefined && dto.code !== building.code) {
      const dup = await this.em.findOne(BuildingEntity, { code: dto.code });
      if (dup) {
        throw new UnprocessableEntityException({
          message: 'Validasi gagal',
          errors: { code: ['Kode gedung sudah digunakan'] },
        });
      }
      building.code = dto.code;
    }
    if (dto.name !== undefined) building.name = dto.name;
    if (dto.address !== undefined) building.address = dto.address;

    await this.em.flush();
    return building;
  }

  async deleteBuilding(id: string): Promise<{ deleted: true }> {
    const building = await this.em.findOne(BuildingEntity, { id });
    if (!building) {
      throw new NotFoundException('Gedung tidak ditemukan');
    }
    await this.em.removeAndFlush(building);
    return { deleted: true };
  }

  async getSettings(buildingId: string) {
    const settings = await this.em.findOne(BuildingSettingEntity, {
      building: buildingId,
    });
    if (!settings) {
      throw new NotFoundException('Pengaturan gedung tidak ditemukan');
    }
    return settings;
  }

  async updateSettings(buildingId: string, dto: UpdateBuildingSettingsDto) {
    const settings = await this.em.findOne(BuildingSettingEntity, {
      building: buildingId,
    });
    if (!settings) {
      throw new NotFoundException('Pengaturan gedung tidak ditemukan');
    }

    for (const [key, value] of Object.entries(dto)) {
      if (value !== undefined) {
        (settings as unknown as Record<string, unknown>)[key] = value;
      }
    }
    await this.em.flush();
    return settings;
  }
}
