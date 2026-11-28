import { Entity, Index, ManyToOne, Property } from '@mikro-orm/core';
import { BaseTimestampEntity } from '../../../common/entities/base-timestamp.entity';
import { RoleEntity } from './role.entity';
import { UserEntity } from './user.entity';

@Entity({ tableName: 'user_roles' })
export class UserRoleEntity extends BaseTimestampEntity {
  @ManyToOne(() => UserEntity, { fieldName: 'user_id', deleteRule: 'cascade' })
  user!: UserEntity;

  @ManyToOne(() => RoleEntity, { fieldName: 'role_id', deleteRule: 'cascade' })
  role!: RoleEntity;

  @Index()
  @Property({ type: 'uuid', nullable: true, fieldName: 'building_id' })
  buildingId?: string | null;
}
