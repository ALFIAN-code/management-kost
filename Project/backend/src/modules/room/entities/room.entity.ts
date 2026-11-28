import {
  Collection,
  Entity,
  Enum,
  Index,
  ManyToOne,
  OneToMany,
  Opt,
  Property,
  Unique,
} from '@mikro-orm/core';
import { BaseTimestampEntity } from '../../../common/entities/base-timestamp.entity';
import { RoomImageEntity } from './room-image.entity';
import { RoomTypeEntity } from './room-type.entity';

export enum RoomPhysicalStatus {
  AVAILABLE = 'available',
  UNDER_MAINTENANCE = 'under_maintenance',
}

@Entity({ tableName: 'rooms' })
@Unique({ properties: ['buildingId', 'roomNumber'] })
export class RoomEntity extends BaseTimestampEntity {
  @Index()
  @Property({ type: 'uuid', fieldName: 'building_id' })
  buildingId!: string;

  @ManyToOne(() => RoomTypeEntity, {
    fieldName: 'room_type_id',
    deleteRule: 'restrict',
  })
  roomType!: RoomTypeEntity;

  @Property({ type: 'varchar', length: 50, fieldName: 'room_number' })
  roomNumber!: string;

  @Property({ type: 'int', default: 1 })
  floor: number & Opt = 1;

  @Property({ type: 'int', default: 1 })
  capacity: number & Opt = 1;

  @Enum({
    items: () => RoomPhysicalStatus,
    default: RoomPhysicalStatus.AVAILABLE,
    fieldName: 'physical_status',
  })
  physicalStatus: RoomPhysicalStatus & Opt = RoomPhysicalStatus.AVAILABLE;

  @Property({
    type: 'numeric',
    precision: 14,
    scale: 2,
    fieldName: 'base_price',
  })
  basePrice!: string;

  @Property({ type: 'text', nullable: true })
  description?: string | null;

  @OneToMany(() => RoomImageEntity, (img) => img.room)
  images = new Collection<RoomImageEntity>(this);
}
