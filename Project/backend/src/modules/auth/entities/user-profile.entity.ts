import { Entity, OneToOne, Property } from '@mikro-orm/core';
import { BaseTimestampEntity } from '../../../common/entities/base-timestamp.entity';
import { UserEntity } from './user.entity';

@Entity({ tableName: 'user_profiles' })
export class UserProfileEntity extends BaseTimestampEntity {
  @OneToOne(() => UserEntity, {
    owner: true,
    fieldName: 'user_id',
    deleteRule: 'cascade',
  })
  user!: UserEntity;

  @Property({
    type: 'varchar',
    length: 50,
    nullable: true,
    fieldName: 'nik_ktp',
  })
  nikKtp?: string | null;

  @Property({ type: 'varchar', length: 20, nullable: true })
  gender?: string | null;

  @Property({ type: 'text', nullable: true })
  address?: string | null;

  @Property({
    type: 'varchar',
    length: 255,
    nullable: true,
    fieldName: 'emergency_contact_name',
  })
  emergencyContactName?: string | null;

  @Property({
    type: 'varchar',
    length: 50,
    nullable: true,
    fieldName: 'emergency_contact_phone',
  })
  emergencyContactPhone?: string | null;

  @Property({
    type: 'varchar',
    length: 500,
    nullable: true,
    fieldName: 'photo_url',
  })
  photoUrl?: string | null;
}
