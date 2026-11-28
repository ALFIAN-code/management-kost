import { MikroOrmModule } from '@mikro-orm/nestjs';
import { Global, Module } from '@nestjs/common';
import { AUTH_QUERY_PORT } from '../../gateway/ports/query-gateway.port';
import { AuthController } from './auth.controller';
import { AuthService } from './auth.service';
import { PermissionEntity } from './entities/permission.entity';
import { RolePermissionEntity } from './entities/role-permission.entity';
import { RoleEntity } from './entities/role.entity';
import { UserProfileEntity } from './entities/user-profile.entity';
import { UserRoleEntity } from './entities/user-role.entity';
import { UserEntity } from './entities/user.entity';
import { KeycloakAdminService } from './keycloak-admin.service';
import { RbacController } from './rbac.controller';

@Global()
@Module({
  imports: [
    MikroOrmModule.forFeature([
      UserEntity,
      UserProfileEntity,
      RoleEntity,
      PermissionEntity,
      UserRoleEntity,
      RolePermissionEntity,
    ]),
  ],
  controllers: [AuthController, RbacController],
  providers: [
    KeycloakAdminService,
    AuthService,
    {
      provide: AUTH_QUERY_PORT,
      useExisting: AuthService,
    },
  ],
  exports: [AUTH_QUERY_PORT],
})
export class AuthModule {}
