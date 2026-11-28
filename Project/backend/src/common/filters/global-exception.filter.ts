import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpException,
  HttpStatus,
  Logger,
} from '@nestjs/common';
import type { Response } from 'express';
import type { ApiResponseEnvelope } from '../interfaces/api-response.interface';

@Catch()
export class GlobalExceptionFilter implements ExceptionFilter {
  private readonly logger = new Logger(GlobalExceptionFilter.name);

  catch(exception: unknown, host: ArgumentsHost): void {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse<Response>();

    if (exception instanceof HttpException) {
      const statusCode = exception.getStatus();
      const raw = exception.getResponse();

      let message = exception.message;
      let errors: Record<string, string[]> | undefined;

      if (typeof raw === 'object' && raw !== null) {
        const obj = raw as Record<string, unknown>;
        if (typeof obj.message === 'string') {
          message = obj.message;
        } else if (Array.isArray(obj.message)) {
          message = 'Validasi gagal';
          errors = { general: obj.message.map(String) };
        }
        if (
          typeof obj.errors === 'object' &&
          obj.errors !== null &&
          !Array.isArray(obj.errors)
        ) {
          errors = obj.errors as Record<string, string[]>;
        }
      }

      const body: ApiResponseEnvelope<null> = {
        status: false,
        message,
        data: null,
        ...(errors ? { errors } : {}),
      };

      response.status(statusCode).json(body);
      return;
    }

    this.logger.error(
      'Unhandled exception',
      exception instanceof Error ? exception.stack : String(exception),
    );

    const body: ApiResponseEnvelope<null> = {
      status: false,
      message: 'Terjadi kesalahan pada server',
      data: null,
    };

    response.status(HttpStatus.INTERNAL_SERVER_ERROR).json(body);
  }
}
