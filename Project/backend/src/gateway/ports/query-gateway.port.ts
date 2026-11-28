export const AUTH_QUERY_PORT = Symbol('AUTH_QUERY_PORT');
export const BUILDING_QUERY_PORT = Symbol('BUILDING_QUERY_PORT');
export const ROOM_QUERY_PORT = Symbol('ROOM_QUERY_PORT');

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

export interface UserBasicSummary {
  id: string;
  name: string;
  email: string;
  phone: string | null;
}

export interface BuildingPolicySummary {
  buildingId: string;
  bookingPolicy: string;
  minRentalMonths: number;
  bookingFeeMode: string;
  dpAmount: string;
  dpExpiryHours: number;
  settlementLeadDays: number;
  cancellationGraceDays: number;
  cancellationFeeType: string;
  cancellationFeeValue: string;
  lateCancellationPolicy: string;
  isFinanceActive: boolean;
}

export interface RoomSummaryForLease {
  id: string;
  buildingId: string;
  roomNumber: string;
  floor: number;
  capacity: number;
  physicalStatus: string;
  basePrice: string;
  roomTypeName: string;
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
  getUsersSummaryByIds(
    userIds: string[],
  ): Promise<Record<string, UserBasicSummary>>;
}

export interface BuildingQueryPort {
  getModuleFlags(buildingId: string): Promise<ModuleFlags | null>;
  buildingExists(buildingId: string): Promise<boolean>;
  getBuildingPolicy(buildingId: string): Promise<BuildingPolicySummary | null>;
}

export interface RoomQueryPort {
  findRoomForLease(
    buildingId: string,
    roomId: string,
  ): Promise<RoomSummaryForLease | null>;
  listRoomsSummaryByBuilding(
    buildingId: string,
  ): Promise<RoomSummaryForLease[]>;
}
