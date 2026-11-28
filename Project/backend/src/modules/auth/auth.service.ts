import { EntityManager } from '@mikro-orm/postgresql';
import {
  ForbiddenException,
  Inject,
  Injectable,
  NotFoundException,
  Optional,
  UnprocessableEntityException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { OnEvent } from '@nestjs/event-emitter';
import { DOMAIN_EVENTS } from '../../gateway/events/domain-events';
import {
  BUILDING_QUERY_PORT,
  type AuthQueryPort,
  type AuthenticatedUser,
  type BuildingQueryPort,
  type KeycloakTokenClaims,
  type UserBasicSummary,
} from '../../gateway/ports/query-gateway.port';
import { AssignUserRoleDto } from './dto/assign-user-role.dto';
import { CreateRoleDto } from './dto/create-role.dto';
import { CreateStaffDto } from './dto/create-staff.dto';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { UpdateRoleDto } from './dto/update-role.dto';
import { PermissionEntity } from './entities/permission.entity';
import { RolePermissionEntity } from './entities/role-permission.entity';
import { RoleEntity } from './entities/role.entity';
import { UserProfileEntity } from './entities/user-profile.entity';
import { UserRoleEntity } from './entities/user-role.entity';
import { UserEntity } from './entities/user.entity';
import { KeycloakAdminService } from './keycloak-admin.service';

@Injectable()
export class AuthService implements AuthQueryPort {
  constructor(
    private readonly em: EntityManager,
    private readonly configService: ConfigService,
    private readonly keycloakAdminService: KeycloakAdminService,
    @Optional()
    @Inject(BUILDING_QUERY_PORT)
    private readonly buildingQueryPort?: BuildingQueryPort,
  ) {}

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
      const profile = this.em.create(UserProfileEntity, { user });
      await this.em.persist([user, profile]).flush();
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

    let userRoles = await this.em.find(
      UserRoleEntity,
      { user },
      { populate: ['role'] },
    );

    const bootstrapOwnerEmail = this.configService.get<string>(
      'BOOTSTRAP_OWNER_EMAIL',
      'owner@kost.local',
    );
    if (
      userRoles.length === 0 &&
      user.email.toLowerCase() === bootstrapOwnerEmail.toLowerCase()
    ) {
      const ownerRole = await this.em.findOne(RoleEntity, { name: 'owner' });
      if (ownerRole) {
        const assignment = this.em.create(UserRoleEntity, {
          user,
          role: ownerRole,
          buildingId: null,
        });
        await this.em.persist(assignment).flush();
        userRoles = [assignment];
      }
    }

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

  async getUsersSummaryByIds(
    userIds: string[],
  ): Promise<Record<string, UserBasicSummary>> {
    if (userIds.length === 0) {
      return {};
    }
    const uniqueIds = Array.from(new Set(userIds));
    const users = await this.em.find(UserEntity, { id: { $in: uniqueIds } });
    const map: Record<string, UserBasicSummary> = {};
    for (const user of users) {
      map[user.id] = {
        id: user.id,
        name: user.name,
        email: user.email,
        phone: user.phone ?? null,
      };
    }
    return map;
  }

  @OnEvent(DOMAIN_EVENTS.OCCUPANCY_CREATED)
  async handleOccupancyCreated(payload: {
    primaryUserId: string;
    buildingId: string;
  }): Promise<void> {
    const user = await this.em.findOne(UserEntity, {
      id: payload.primaryUserId,
    });
    if (!user) {
      return;
    }
    const existing = await this.em.findOne(UserRoleEntity, {
      user,
      buildingId: payload.buildingId,
    });
    if (existing) {
      return;
    }
    const residentRole = await this.em.findOne(RoleEntity, {
      name: 'resident',
    });
    if (!residentRole) {
      return;
    }
    const ur = this.em.create(UserRoleEntity, {
      user,
      role: residentRole,
      buildingId: payload.buildingId,
    });
    await this.em.persist(ur).flush();
  }

  async getMeDetails(user: AuthenticatedUser, buildingId?: string) {
    const userEntity = await this.em.findOne(UserEntity, { id: user.id });
    const profile = await this.em.findOne(UserProfileEntity, {
      user: user.id,
    });
    const permissions = user.isOwner
      ? ['*']
      : await this.getUserPermissions(user.id, buildingId);

    return {
      ...user,
      phone: userEntity?.phone ?? null,
      profile: profile
        ? {
            nikKtp: profile.nikKtp ?? null,
            gender: profile.gender ?? null,
            address: profile.address ?? null,
            emergencyContactName: profile.emergencyContactName ?? null,
            emergencyContactPhone: profile.emergencyContactPhone ?? null,
            photoUrl: profile.photoUrl ?? null,
          }
        : null,
      permissions,
    };
  }

  async updateProfile(userId: string, dto: UpdateProfileDto) {
    const user = await this.em.findOne(UserEntity, { id: userId });
    if (!user) {
      throw new NotFoundException('Pengguna tidak ditemukan');
    }
    if (dto.name !== undefined) user.name = dto.name;
    if (dto.phone !== undefined) user.phone = dto.phone;

    let profile = await this.em.findOne(UserProfileEntity, { user });
    if (!profile) {
      profile = this.em.create(UserProfileEntity, { user });
      this.em.persist(profile);
    }
    if (dto.nikKtp !== undefined) profile.nikKtp = dto.nikKtp;
    if (dto.gender !== undefined) profile.gender = dto.gender;
    if (dto.address !== undefined) profile.address = dto.address;
    if (dto.emergencyContactName !== undefined) {
      profile.emergencyContactName = dto.emergencyContactName;
    }
    if (dto.emergencyContactPhone !== undefined) {
      profile.emergencyContactPhone = dto.emergencyContactPhone;
    }
    if (dto.photoUrl !== undefined) profile.photoUrl = dto.photoUrl;

    await this.em.flush();

    return {
      id: user.id,
      name: user.name,
      email: user.email,
      phone: user.phone ?? null,
      profile: {
        nikKtp: profile.nikKtp ?? null,
        gender: profile.gender ?? null,
        address: profile.address ?? null,
        emergencyContactName: profile.emergencyContactName ?? null,
        emergencyContactPhone: profile.emergencyContactPhone ?? null,
        photoUrl: profile.photoUrl ?? null,
      },
    };
  }

  async listPermissions(moduleFilter?: string) {
    const where = moduleFilter ? { module: moduleFilter } : {};
    return this.em.find(PermissionEntity, where, {
      orderBy: { module: 'ASC', name: 'ASC' },
    });
  }

  async listRoles() {
    const roles = await this.em.find(RoleEntity, {}, { orderBy: { name: 'ASC' } });
    const rolePerms = await this.em.find(
      RolePermissionEntity,
      {},
      { populate: ['permission', 'role'] },
    );

    const permMap = new Map<string, PermissionEntity[]>();
    for (const rp of rolePerms) {
      const list = permMap.get(rp.role.id) ?? [];
      list.push(rp.permission);
      permMap.set(rp.role.id, list);
    }

    return roles.map((role) => ({
      id: role.id,
      name: role.name,
      displayName: role.displayName,
      description: role.description ?? null,
      isSystem: role.isSystem,
      permissions: permMap.get(role.id) ?? [],
    }));
  }

  async createRole(dto: CreateRoleDto) {
    const existing = await this.em.findOne(RoleEntity, { name: dto.name });
    if (existing) {
      throw new UnprocessableEntityException({
        message: 'Validasi gagal',
        errors: { name: ['Nama role sudah digunakan'] },
      });
    }

    const permissions = await this.resolvePermissions(dto.permissionIds);
    const role = this.em.create(RoleEntity, {
      name: dto.name,
      displayName: dto.displayName,
      description: dto.description ?? null,
      isSystem: false,
    });

    const links = permissions.map((permission) =>
      this.em.create(RolePermissionEntity, { role, permission }),
    );
    await this.em.persist([role, ...links]).flush();

    return {
      id: role.id,
      name: role.name,
      displayName: role.displayName,
      description: role.description ?? null,
      isSystem: role.isSystem,
      permissions,
    };
  }

  async updateRole(
    roleId: string,
    dto: UpdateRoleDto,
  ): Promise<{
    id: string;
    name: string;
    displayName: string;
    description: string | null;
    isSystem: boolean;
    permissions: PermissionEntity[];
  }> {
    const role = await this.em.findOne(RoleEntity, { id: roleId });
    if (!role) {
      throw new NotFoundException('Role tidak ditemukan');
    }

    if (dto.name !== undefined && dto.name !== role.name) {
      if (role.isSystem) {
        throw new UnprocessableEntityException({
          message: 'Validasi gagal',
          errors: { name: ['Nama role sistem tidak dapat diubah'] },
        });
      }
      const dup = await this.em.findOne(RoleEntity, { name: dto.name });
      if (dup) {
        throw new UnprocessableEntityException({
          message: 'Validasi gagal',
          errors: { name: ['Nama role sudah digunakan'] },
        });
      }
      role.name = dto.name;
    }

    if (dto.displayName !== undefined) role.displayName = dto.displayName;
    if (dto.description !== undefined) role.description = dto.description;

    if (dto.permissionIds !== undefined) {
      const permissions = await this.resolvePermissions(dto.permissionIds);
      const currentLinks = await this.em.find(RolePermissionEntity, { role });
      this.em.remove(currentLinks);
      const nextLinks = permissions.map((permission) =>
        this.em.create(RolePermissionEntity, { role, permission }),
      );
      this.em.persist(nextLinks);
    }

    await this.em.flush();
    const updatedLinks = await this.em.find(
      RolePermissionEntity,
      { role },
      { populate: ['permission'] },
    );

    return {
      id: role.id,
      name: role.name,
      displayName: role.displayName,
      description: role.description ?? null,
      isSystem: role.isSystem,
      permissions: updatedLinks.map((l) => l.permission as PermissionEntity),
    };
  }

  async deleteRole(roleId: string): Promise<{ deleted: true }> {
    const role = await this.em.findOne(RoleEntity, { id: roleId });
    if (!role) {
      throw new NotFoundException('Role tidak ditemukan');
    }
    if (role.isSystem) {
      throw new UnprocessableEntityException({
        message: 'Validasi gagal',
        errors: { role: ['Role bawaan sistem tidak boleh dihapus'] },
      });
    }
    await this.em.removeAndFlush(role);
    return { deleted: true };
  }

  async listUsers(buildingId?: string) {
    const users = await this.em.find(UserEntity, {}, { orderBy: { name: 'ASC' } });
    const allUserRoles = await this.em.find(
      UserRoleEntity,
      {},
      { populate: ['role'] },
    );

    return users
      .map((u) => {
        const assignments = allUserRoles
          .filter((ur) => ur.user.id === u.id)
          .filter(
            (ur) =>
              !buildingId ||
              ur.buildingId === buildingId ||
              ur.buildingId === null,
          )
          .map((ur) => ({
            id: ur.id,
            roleId: ur.role.id,
            roleName: ur.role.name,
            displayName: ur.role.displayName,
            buildingId: ur.buildingId ?? null,
          }));
        return {
          id: u.id,
          name: u.name,
          email: u.email,
          phone: u.phone ?? null,
          isActive: u.isActive,
          roles: assignments,
        };
      })
      .filter((u) => !buildingId || u.roles.length > 0);
  }

  async assignRole(
    userId: string,
    dto: AssignUserRoleDto,
    actor: AuthenticatedUser,
  ) {
    const user = await this.em.findOne(UserEntity, { id: userId });
    if (!user) {
      throw new NotFoundException('Pengguna tidak ditemukan');
    }

    const role = await this.em.findOne(RoleEntity, { id: dto.roleId });
    if (!role) {
      throw new NotFoundException('Role tidak ditemukan');
    }

    const buildingId = dto.buildingId ?? null;
    if (buildingId === null && !actor.isOwner) {
      throw new ForbiddenException(
        'Hanya Pemilik yang dapat menetapkan role global lintas gedung',
      );
    }

    if (buildingId !== null && this.buildingQueryPort) {
      const exists = await this.buildingQueryPort.buildingExists(buildingId);
      if (!exists) {
        throw new NotFoundException('Gedung tidak ditemukan');
      }
    }

    const existing = await this.em.findOne(UserRoleEntity, {
      user,
      role,
      buildingId,
    });
    if (existing) {
      return {
        id: existing.id,
        userId: user.id,
        roleId: role.id,
        roleName: role.name,
        buildingId: existing.buildingId ?? null,
      };
    }

    const ur = this.em.create(UserRoleEntity, { user, role, buildingId });
    await this.em.persist(ur).flush();

    return {
      id: ur.id,
      userId: user.id,
      roleId: role.id,
      roleName: role.name,
      buildingId: ur.buildingId ?? null,
    };
  }

  async revokeRole(
    userId: string,
    userRoleId: string,
  ): Promise<{ deleted: true }> {
    const ur = await this.em.findOne(
      UserRoleEntity,
      { id: userRoleId, user: userId },
      { populate: ['role'] },
    );
    if (!ur) {
      throw new NotFoundException('Penugasan role pengguna tidak ditemukan');
    }

    if (ur.role.name === 'owner' && ur.buildingId === null) {
      const ownerCount = await this.em.count(UserRoleEntity, {
        role: ur.role,
        buildingId: null,
      });
      if (ownerCount <= 1) {
        throw new UnprocessableEntityException({
          message: 'Validasi gagal',
          errors: { role: ['Pemilik terakhir sistem tidak dapat dicabut'] },
        });
      }
    }

    await this.em.removeAndFlush(ur);
    return { deleted: true };
  }

  async createStaff(dto: CreateStaffDto, actor: AuthenticatedUser) {
    const existingEmail = await this.em.findOne(UserEntity, {
      email: dto.email,
    });
    if (existingEmail) {
      throw new UnprocessableEntityException({
        message: 'Validasi gagal',
        errors: { email: ['Email staf sudah terdaftar'] },
      });
    }

    const role = await this.em.findOne(RoleEntity, { id: dto.roleId });
    if (!role) {
      throw new NotFoundException('Role tidak ditemukan');
    }

    const buildingId = dto.buildingId ?? null;
    if (buildingId === null && !actor.isOwner) {
      throw new ForbiddenException(
        'Hanya Pemilik yang dapat membuat staf dengan cakupan global',
      );
    }

    if (buildingId !== null && this.buildingQueryPort) {
      const exists = await this.buildingQueryPort.buildingExists(buildingId);
      if (!exists) {
        throw new NotFoundException('Gedung tidak ditemukan');
      }
    }

    const keycloakSub = await this.keycloakAdminService.createUser({
      email: dto.email,
      name: dto.name,
      password: dto.password,
    });

    const user = this.em.create(UserEntity, {
      keycloakSub,
      name: dto.name,
      email: dto.email,
      phone: dto.phone ?? null,
      isActive: true,
    });
    const profile = this.em.create(UserProfileEntity, { user });
    const assignment = this.em.create(UserRoleEntity, {
      user,
      role,
      buildingId,
    });

    await this.em.persist([user, profile, assignment]).flush();

    return {
      id: user.id,
      keycloakSub: user.keycloakSub,
      name: user.name,
      email: user.email,
      phone: user.phone ?? null,
      role: {
        id: assignment.id,
        roleId: role.id,
        roleName: role.name,
        displayName: role.displayName,
        buildingId,
      },
    };
  }

  private async resolvePermissions(
    permissionIds: string[],
  ): Promise<PermissionEntity[]> {
    if (permissionIds.length === 0) {
      return [];
    }
    const permissions = await this.em.find(PermissionEntity, {
      id: { $in: permissionIds },
    });
    if (permissions.length !== permissionIds.length) {
      throw new UnprocessableEntityException({
        message: 'Validasi gagal',
        errors: { permissionIds: ['Sebagian ID izin tidak ditemukan'] },
      });
    }
    return permissions;
  }
}
