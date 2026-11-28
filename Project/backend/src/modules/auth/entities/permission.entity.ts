import { Entity, Property, Unique } from '@mikro-orm/core';
import { BaseTimestampEntity } from '../../../common/entities/base-timestamp.entity';

@Entity({ tableName: 'permissions' })
export class PermissionEntity extends BaseTimestampEntity {
  @Unique()
  @Property({ type: 'varchar', length: 150 })
  name!: string;

  @Property({ type: 'varchar', length: 100 })
  module!: string;

  @Property({ type: 'text', nullable: true })
  description?: string | null;
}
