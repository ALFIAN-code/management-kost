import { SetMetadata } from '@nestjs/common';

export const REQUIRE_BUILDING_KEY = 'requireBuilding';
export const RequireBuilding = () => SetMetadata(REQUIRE_BUILDING_KEY, true);
