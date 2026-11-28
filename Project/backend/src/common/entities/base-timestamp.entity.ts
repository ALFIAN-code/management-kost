import { Opt, PrimaryKey, Property } from '@mikro-orm/core';

export abstract class BaseTimestampEntity {
  @PrimaryKey({ type: 'uuid', defaultRaw: 'gen_random_uuid()' })
  id!: string;

  @Property({ type: 'timestamptz', onCreate: () => new Date() })
  createdAt: Date & Opt = new Date();

  @Property({
    type: 'timestamptz',
    onCreate: () => new Date(),
    onUpdate: () => new Date(),
  })
  updatedAt: Date & Opt = new Date();
}
