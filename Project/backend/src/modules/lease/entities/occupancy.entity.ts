import {
  Collection,
  Entity,
  Enum,
  Index,
  OneToMany,
  Property,
} from '@mikro-orm/core';
import { BaseTimestampEntity } from '../../../common/entities/base-timestamp.entity';
import { OccupancyMemberEntity } from './occupancy-member.entity';

export enum OccupancyStatus {
  PENDING_APPROVAL = 'pending_approval',
  PENDING_PAYMENT = 'pending_payment',
  RESERVED = 'reserved',
  ACTIVE = 'active',
  COMPLETED = 'completed',
  REJECTED = 'rejected',
  EXPIRED = 'expired',
  CANCELLED = 'cancelled',
}

@Entity({ tableName: 'occupancies' })
export class OccupancyEntity extends BaseTimestampEntity {
  @Index()
  @Property({ type: 'uuid', fieldName: 'building_id' })
  buildingId!: string;

  @Index()
  @Property({ type: 'uuid', fieldName: 'room_id' })
  roomId!: string;

  @Index()
  @Property({ type: 'uuid', fieldName: 'primary_user_id' })
  primaryUserId!: string;

  @Property({ type: 'date', fieldName: 'start_date' })
  startDate!: string;

  @Property({ type: 'date', fieldName: 'end_date' })
  endDate!: string;

  @Index()
  @Enum({ items: () => OccupancyStatus })
  status!: OccupancyStatus;

  @Property({
    type: 'numeric',
    precision: 14,
    scale: 2,
    fieldName: 'agreed_price',
  })
  agreedPrice!: string;

  @OneToMany(() => OccupancyMemberEntity, (m) => m.occupancy)
  members = new Collection<OccupancyMemberEntity>(this);
}
