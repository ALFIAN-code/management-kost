export const AUTH_QUERY_PORT = Symbol('AUTH_QUERY_PORT');
export const BUILDING_QUERY_PORT = Symbol('BUILDING_QUERY_PORT');

export type OptionalModuleKey =
  | 'finance'
  | 'maintenance'
  | 'inventory'
  | 'guest'
  | 'notification'
  | 'ai';

export type ModuleFlags = Record<OptionalModuleKey, boolean>;

export interface KeycloakTokenClaims {
  sub: string;
  email?: string;
  name?: string;
  preferred_username?: string;
}

export interface UserRoleSummary {
  roleName: string;
  buildingId: string | null;
}

export interface AuthenticatedUser {
  id: string;
  keycloakSub: string;
  email: string;
  name: string;
  isOwner: boolean;
  roles: UserRoleSummary[];
  accessibleBuildingIds: string[];
}

export interface AuthQueryPort {
  findOrCreateFromKeycloak(
    claims: KeycloakTokenClaims,
  ): Promise<AuthenticatedUser>;
  hasBuildingAccess(userId: string, buildingId: string): Promise<boolean>;
  getUserPermissions(
    userId: string,
    buildingId?: string,
  ): Promise<string[]>;
}

export interface BuildingQueryPort {
  getModuleFlags(buildingId: string): Promise<ModuleFlags | null>;
}
