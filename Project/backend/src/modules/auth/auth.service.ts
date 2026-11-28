import { EntityManager } from '@mikro-orm/postgresql';
import { Injectable } from '@nestjs/common';
import type {
  AuthQueryPort,
  AuthenticatedUser,
  KeycloakTokenClaims,
} from '../../gateway/ports/query-gateway.port';
import { RolePermissionEntity } from './entities/role-permission.entity';
import { RoleEntity } from './entities/role.entity';
import { UserRoleEntity } from './entities/user-role.entity';
import { UserEntity } from './entities/user.entity';

@Injectable()
export class AuthService implements AuthQueryPort {
  constructor(private readonly em: EntityManager) {}

  async findOrCreateFromKeycloak(
    claims: KeycloakTokenClaims,
  ): Promise<AuthenticatedUser> {
    let user = await this.em.findOne(UserEntity, {
      keycloakSub: claims.sub,
    });

    const email =
      claims.email ?? claims.preferred_username ?? `${claims.sub}@local`;
    const name = claims.name ?? claims.preferred_username ?? email;

    if (!user) {
      user = this.em.create(UserEntity, {
        keycloakSub: claims.sub,
        email,
        name,
        isActive: true,
        lastLoginAt: new Date(),
      });
      await this.em.persistAndFlush(user);
    } else {
      user.lastLoginAt = new Date();
      if (claims.email && user.email !== claims.email) {
        user.email = claims.email;
      }
      if (claims.name && user.name !== claims.name) {
        user.name = claims.name;
      }
      await this.em.flush();
    }

    const userRoles = await this.em.find(
      UserRoleEntity,
      { user },
      { populate: ['role'] },
    );

    const roles = userRoles.map((ur) => ({
      roleName: ur.role.name,
      buildingId: ur.buildingId ?? null,
    }));

    const isOwner = roles.some(
      (r) => r.roleName === 'owner' && r.buildingId === null,
    );

    const accessibleBuildingIds = Array.from(
      new Set(
        roles
          .map((r) => r.buildingId)
          .filter((id): id is string => typeof id === 'string'),
      ),
    );

    return {
      id: user.id,
      keycloakSub: user.keycloakSub,
      email: user.email,
      name: user.name,
      isOwner,
      roles,
      accessibleBuildingIds,
    };
  }

  async hasBuildingAccess(
    userId: string,
    buildingId: string,
  ): Promise<boolean> {
    const userRoles = await this.em.find(
      UserRoleEntity,
      { user: userId },
      { populate: ['role'] },
    );

    const isOwner = userRoles.some(
      (ur) => ur.role.name === 'owner' && ur.buildingId === null,
    );
    if (isOwner) {
      return true;
    }

    return userRoles.some((ur) => ur.buildingId === buildingId);
  }

  async getUserPermissions(
    userId: string,
    buildingId?: string,
  ): Promise<string[]> {
    const userRoles = await this.em.find(
      UserRoleEntity,
      { user: userId },
      { populate: ['role'] },
    );

    const matchingRoles: RoleEntity[] = userRoles
      .filter(
        (ur) =>
          ur.buildingId === null ||
          (buildingId !== undefined && ur.buildingId === buildingId),
      )
      .map((ur) => ur.role);

    if (matchingRoles.length === 0) {
      return [];
    }

    const rolePermissions = await this.em.find(
      RolePermissionEntity,
      { role: { $in: matchingRoles.map((r) => r.id) } },
      { populate: ['permission'] },
    );

    return Array.from(
      new Set(rolePermissions.map((rp) => rp.permission.name)),
    );
  }
}
