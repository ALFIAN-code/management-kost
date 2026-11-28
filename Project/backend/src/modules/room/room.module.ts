import { MikroOrmModule } from '@mikro-orm/nestjs';
import { Global, Module } from '@nestjs/common';
import { ROOM_QUERY_PORT } from '../../gateway/ports/query-gateway.port';
import { RoomImageEntity } from './entities/room-image.entity';
import { RoomTypeEntity } from './entities/room-type.entity';
import { RoomEntity } from './entities/room.entity';
import { RoomController } from './room.controller';
import { RoomService } from './room.service';

@Global()
@Module({
  imports: [
    MikroOrmModule.forFeature([RoomTypeEntity, RoomEntity, RoomImageEntity]),
  ],
  controllers: [RoomController],
  providers: [
    RoomService,
    {
      provide: ROOM_QUERY_PORT,
      useExisting: RoomService,
    },
  ],
  exports: [ROOM_QUERY_PORT],
})
export class RoomModule {}
