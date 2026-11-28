import * as fs from 'node:fs';
import * as path from 'node:path';
import {
  UnprocessableEntityException,
  ValidationError,
  ValidationPipe,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { NestFactory } from '@nestjs/core';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { AppModule } from './app.module';

function formatValidationErrors(
  validationErrors: ValidationError[],
): Record<string, string[]> {
  const result: Record<string, string[]> = {};
  for (const error of validationErrors) {
    if (error.constraints) {
      result[error.property] = Object.values(error.constraints);
    } else if (error.children && error.children.length > 0) {
      const nested = formatValidationErrors(error.children);
      for (const [key, messages] of Object.entries(nested)) {
        result[`${error.property}.${key}`] = messages;
      }
    }
  }
  return result;
}

async function bootstrap(): Promise<void> {
  const app = await NestFactory.create<NestExpressApplication>(AppModule);
  const configService = app.get(ConfigService);

  // TODO(storage): Migrasi penyimpanan lokal uploads/ ke Object Storage (MinIO/S3) untuk produksi multi-instance
  const uploadsDir = path.join(process.cwd(), 'uploads', 'rooms');
  fs.mkdirSync(uploadsDir, { recursive: true });
  app.useStaticAssets(path.join(process.cwd(), 'uploads'), {
    prefix: '/uploads/',
  });

  app.setGlobalPrefix('api/v1');

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
      exceptionFactory: (errors) =>
        new UnprocessableEntityException({
          message: 'Validasi gagal',
          errors: formatValidationErrors(errors),
        }),
    }),
  );

  const rawOrigins = configService.get<string>(
    'CORS_ORIGINS',
    'http://localhost:8081,http://localhost:3000',
  );
  app.enableCors({
    origin: rawOrigins.split(',').map((item) => item.trim()),
    credentials: true,
  });

  const swaggerConfig = new DocumentBuilder()
    .setTitle('Kost Management Multi-Gedung API')
    .setDescription(
      'REST API Modular Monolith (4 Modul Core + 6 Modul Opsional)',
    )
    .setVersion('1.0.0')
    .addBearerAuth()
    .addApiKey(
      { type: 'apiKey', name: 'X-Building-ID', in: 'header' },
      'X-Building-ID',
    )
    .build();

  const document = SwaggerModule.createDocument(app, swaggerConfig);
  SwaggerModule.setup('api/docs', app, document);

  const port = Number(configService.get<string>('PORT', '3000'));
  await app.listen(port);
}

void bootstrap();
