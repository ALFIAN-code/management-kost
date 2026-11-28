import { Entity, Opt, Property, Unique } from '@mikro-orm/core';
import { BaseTimestampEntity } from '../../../common/entities/base-timestamp.entity';

@Entity({ tableName: 'roles' })
export class RoleEntity extends BaseTimestampEntity {
  @Unique()
  @Property({ type: 'varchar', length: 100 })
  name!: string;

  @Property({ type: 'varchar', length: 150, fieldName: 'display_name' })
  displayName!: string;

  @Property({ type: 'text', nullable: true })
  description?: string | null;

  @Property({ type: 'boolean', default: false, fieldName: 'is_system' })
  isSystem: boolean & Opt = false;
}
