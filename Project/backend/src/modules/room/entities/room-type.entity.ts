import { Entity, Index, Opt, Property } from '@mikro-orm/core';
import { BaseTimestampEntity } from '../../../common/entities/base-timestamp.entity';

@Entity({ tableName: 'room_types' })
export class RoomTypeEntity extends BaseTimestampEntity {
  @Index()
  @Property({ type: 'uuid', fieldName: 'building_id' })
  buildingId!: string;

  @Property({ type: 'varchar', length: 150 })
  name!: string;

  @Property({ type: 'jsonb', default: '[]' })
  facilities: string[] & Opt = [];
}
