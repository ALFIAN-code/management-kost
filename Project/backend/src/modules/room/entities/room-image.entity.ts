import { Entity, ManyToOne, Opt, Property } from '@mikro-orm/core';
import { BaseTimestampEntity } from '../../../common/entities/base-timestamp.entity';
import { RoomEntity } from './room.entity';

@Entity({ tableName: 'room_images' })
export class RoomImageEntity extends BaseTimestampEntity {
  @ManyToOne(() => RoomEntity, { fieldName: 'room_id', deleteRule: 'cascade' })
  room!: RoomEntity;

  @Property({ type: 'varchar', length: 500, fieldName: 'image_url' })
  imageUrl!: string;

  @Property({ type: 'boolean', default: false, fieldName: 'is_primary' })
  isPrimary: boolean & Opt = false;

  @Property({ type: 'int', default: 0, fieldName: 'sort_order' })
  sortOrder: number & Opt = 0;
}
