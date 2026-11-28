import { Entity, Opt, Property, Unique } from '@mikro-orm/core';
import { BaseTimestampEntity } from '../../../common/entities/base-timestamp.entity';

@Entity({ tableName: 'buildings' })
export class BuildingEntity extends BaseTimestampEntity {
  @Unique()
  @Property({ type: 'varchar', length: 50 })
  code!: string;

  @Property({ type: 'varchar', length: 255 })
  name!: string;

  @Property({ type: 'text' })
  address!: string;

  @Property({ type: 'int', default: 0, fieldName: 'total_rooms' })
  totalRooms: number & Opt = 0;
}
