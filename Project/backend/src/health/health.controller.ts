import { Controller, Get } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { Public } from '../common/decorators/public.decorator';

export interface HealthStatus {
  service: string;
  status: 'ok';
  timestamp: string;
}

@ApiTags('Health')
@Controller('health')
export class HealthController {
  @Public()
  @Get()
  @ApiOperation({ summary: 'Periksa status layanan backend' })
  check(): HealthStatus {
    return {
      service: 'kost-management-backend',
      status: 'ok',
      timestamp: new Date().toISOString(),
    };
  }
}
