import { MikroOrmModule } from '@mikro-orm/nestjs';
import { Module } from '@nestjs/common';
import { BUILDING_QUERY_PORT } from '../../gateway/ports/query-gateway.port';
import { BuildingService } from './building.service';
import { BuildingSettingEntity } from './entities/building-setting.entity';
import { BuildingEntity } from './entities/building.entity';

@Module({
  imports: [
    MikroOrmModule.forFeature([BuildingEntity, BuildingSettingEntity]),
  ],
  providers: [
    BuildingService,
    {
      provide: BUILDING_QUERY_PORT,
      useExisting: BuildingService,
    },
  ],
  exports: [BUILDING_QUERY_PORT],
})
export class BuildingModule {}
