import { createParamDecorator, ExecutionContext } from '@nestjs/common';

export const CurrentBuildingId = createParamDecorator(
  (_data: unknown, ctx: ExecutionContext): string | undefined => {
    const request = ctx.switchToHttp().getRequest<{ buildingId?: string }>();
    return request.buildingId;
  },
);
