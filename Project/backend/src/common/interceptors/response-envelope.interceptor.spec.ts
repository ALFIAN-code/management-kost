import { CallHandler, ExecutionContext } from '@nestjs/common';
import { lastValueFrom, of } from 'rxjs';
import { ResponseEnvelopeInterceptor } from './response-envelope.interceptor';

describe('ResponseEnvelopeInterceptor', () => {
  const interceptor = new ResponseEnvelopeInterceptor();
  const mockContext = {} as ExecutionContext;

  it('membungkus respons objek tunggal dengan status true dan message OK', async () => {
    const next: CallHandler = { handle: () => of({ id: '123', name: 'A01' }) };
    const result = await lastValueFrom(interceptor.intercept(mockContext, next));

    expect(result).toEqual({
      status: true,
      message: 'OK',
      data: { id: '123', name: 'A01' },
    });
  });

  it('membungkus payload terpaginasi lengkap dengan meta', async () => {
    const next: CallHandler = {
      handle: () =>
        of({
          items: [{ id: '1' }],
          meta: { page: 1, limit: 20, total: 1, totalPages: 1 },
        }),
    };
    const result = await lastValueFrom(interceptor.intercept(mockContext, next));

    expect(result).toEqual({
      status: true,
      message: 'OK',
      data: [{ id: '1' }],
      meta: { page: 1, limit: 20, total: 1, totalPages: 1 },
    });
  });
});
