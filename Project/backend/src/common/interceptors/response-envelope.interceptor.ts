import {
  CallHandler,
  ExecutionContext,
  Injectable,
  NestInterceptor,
} from '@nestjs/common';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import type {
  ApiResponseEnvelope,
  PaginatedPayload,
} from '../interfaces/api-response.interface';

function isPaginatedPayload(val: unknown): val is PaginatedPayload<unknown> {
  return (
    typeof val === 'object' &&
    val !== null &&
    'items' in val &&
    'meta' in val &&
    Array.isArray((val as PaginatedPayload<unknown>).items)
  );
}

function isApiResponseEnvelope(val: unknown): val is ApiResponseEnvelope {
  return (
    typeof val === 'object' &&
    val !== null &&
    'status' in val &&
    'message' in val &&
    'data' in val &&
    typeof (val as Record<string, unknown>).status === 'boolean' &&
    typeof (val as Record<string, unknown>).message === 'string'
  );
}

@Injectable()
export class ResponseEnvelopeInterceptor<T>
  implements NestInterceptor<T, ApiResponseEnvelope<unknown>>
{
  intercept(
    _context: ExecutionContext,
    next: CallHandler<T>,
  ): Observable<ApiResponseEnvelope<unknown>> {
    return next.handle().pipe(
      map((payload) => {
        if (isApiResponseEnvelope(payload)) {
          return payload;
        }

        if (isPaginatedPayload(payload)) {
          return {
            status: true,
            message: 'OK',
            data: payload.items,
            meta: payload.meta,
          };
        }

        return {
          status: true,
          message: 'OK',
          data: payload ?? null,
        };
      }),
    );
  }
}
