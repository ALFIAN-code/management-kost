import { Entity, ManyToOne, PrimaryKeyProp } from '@mikro-orm/core';
import { PermissionEntity } from './permission.entity';
import { RoleEntity } from './role.entity';

@Entity({ tableName: 'role_permissions' })
export class RolePermissionEntity {
  @ManyToOne(() => RoleEntity, {
    primary: true,
    fieldName: 'role_id',
    deleteRule: 'cascade',
  })
  role!: RoleEntity;

  @ManyToOne(() => PermissionEntity, {
    primary: true,
    fieldName: 'permission_id',
    deleteRule: 'cascade',
  })
  permission!: PermissionEntity;

  [PrimaryKeyProp]?: ['role', 'permission'];
}
