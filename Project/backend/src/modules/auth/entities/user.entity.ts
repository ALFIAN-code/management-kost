import { Entity, Opt, Property, Unique } from '@mikro-orm/core';
import { BaseTimestampEntity } from '../../../common/entities/base-timestamp.entity';

@Entity({ tableName: 'users' })
export class UserEntity extends BaseTimestampEntity {
  @Unique()
  @Property({ type: 'varchar', length: 255, fieldName: 'keycloak_sub' })
  keycloakSub!: string;

  @Property({ type: 'varchar', length: 255 })
  name!: string;

  @Unique()
  @Property({ type: 'varchar', length: 255 })
  email!: string;

  @Property({ type: 'varchar', length: 50, nullable: true })
  phone?: string | null;

  @Property({ type: 'boolean', default: true, fieldName: 'is_active' })
  isActive: boolean & Opt = true;

  @Property({
    type: 'timestamptz',
    nullable: true,
    fieldName: 'last_login_at',
  })
  lastLoginAt?: Date | null;
}
