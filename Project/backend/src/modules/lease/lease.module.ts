import { MikroOrmModule } from '@mikro-orm/nestjs';
import { Module } from '@nestjs/common';
import { OccupancyMemberEntity } from './entities/occupancy-member.entity';
import { OccupancyEntity } from './entities/occupancy.entity';
import { LeaseController } from './lease.controller';
import { LeaseService } from './lease.service';

@Module({
  imports: [
    MikroOrmModule.forFeature([OccupancyEntity, OccupancyMemberEntity]),
  ],
  controllers: [LeaseController],
  providers: [LeaseService],
})
export class LeaseModule {}
