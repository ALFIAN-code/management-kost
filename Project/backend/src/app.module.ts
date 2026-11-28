import { MikroOrmModule } from '@mikro-orm/nestjs';
import { PostgreSqlDriver } from '@mikro-orm/postgresql';
import { Module } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { APP_FILTER, APP_GUARD, APP_INTERCEPTOR } from '@nestjs/core';
import { EventEmitterModule } from '@nestjs/event-emitter';
import { ScheduleModule } from '@nestjs/schedule';
import { GlobalExceptionFilter } from './common/filters/global-exception.filter';
import { ResponseEnvelopeInterceptor } from './common/interceptors/response-envelope.interceptor';
import { GatewayModule } from './gateway/gateway.module';
import { JwtAuthGuard } from './gateway/guards/jwt-auth.guard';
import { ModuleToggleGuard } from './gateway/guards/module-toggle.guard';
import { PermissionGuard } from './gateway/guards/permission.guard';
import { TenantScopeGuard } from './gateway/guards/tenant-scope.guard';
import { HealthController } from './health/health.controller';
import { AiAssistantModule } from './modules/ai-assistant/ai-assistant.module';
import { AuthModule } from './modules/auth/auth.module';
import { BuildingModule } from './modules/building/building.module';
import { FinanceModule } from './modules/finance/finance.module';
import { GuestModule } from './modules/guest/guest.module';
import { InventoryModule } from './modules/inventory/inventory.module';
import { LeaseModule } from './modules/lease/lease.module';
import { MaintenanceModule } from './modules/maintenance/maintenance.module';
import { NotificationModule } from './modules/notification/notification.module';
import { RoomModule } from './modules/room/room.module';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    EventEmitterModule.forRoot(),
    ScheduleModule.forRoot(),
    MikroOrmModule.forRootAsync({
      driver: PostgreSqlDriver,
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        driver: PostgreSqlDriver,
        host: config.get<string>('DB_HOST', '127.0.0.1'),
        port: Number(config.get<string>('DB_PORT', '5432')),
        dbName: config.get<string>('DB_NAME', 'kost_management'),
        user: config.get<string>('DB_USER', 'kost_admin'),
        password: config.get<string>('DB_PASS', 'kost_secret_dev'),
        clientUrl: config.get<string>('DATABASE_URL') || undefined,
        autoLoadEntities: true,
        debug: config.get<string>('NODE_ENV') === 'development',
      }),
    }),
    GatewayModule,
    AuthModule,
    BuildingModule,
    RoomModule,
    LeaseModule,
    FinanceModule,
    MaintenanceModule,
    InventoryModule,
    GuestModule,
    NotificationModule,
    AiAssistantModule,
  ],
  controllers: [HealthController],
  providers: [
    { provide: APP_GUARD, useClass: JwtAuthGuard },
    { provide: APP_GUARD, useClass: TenantScopeGuard },
    { provide: APP_GUARD, useClass: ModuleToggleGuard },
    { provide: APP_GUARD, useClass: PermissionGuard },
    { provide: APP_INTERCEPTOR, useClass: ResponseEnvelopeInterceptor },
    { provide: APP_FILTER, useClass: GlobalExceptionFilter },
  ],
})
export class AppModule {}
