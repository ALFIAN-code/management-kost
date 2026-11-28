import { Entity, Index, ManyToOne, Opt, Property } from '@mikro-orm/core';
import { BaseTimestampEntity } from '../../../common/entities/base-timestamp.entity';
import { OccupancyEntity } from './occupancy.entity';

@Entity({ tableName: 'occupancy_members' })
export class OccupancyMemberEntity extends BaseTimestampEntity {
  @ManyToOne(() => OccupancyEntity, {
    fieldName: 'occupancy_id',
    deleteRule: 'cascade',
  })
  occupancy!: OccupancyEntity;

  @Index()
  @Property({ type: 'uuid', fieldName: 'user_id' })
  userId!: string;

  @Property({ type: 'int', default: 1, fieldName: 'slot_number' })
  slotNumber: number & Opt = 1;

  @Property({
    type: 'timestamptz',
    nullable: true,
    fieldName: 'check_in_at',
  })
  checkInAt?: Date | null;

  @Property({
    type: 'timestamptz',
    nullable: true,
    fieldName: 'check_out_at',
  })
  checkOutAt?: Date | null;
}
