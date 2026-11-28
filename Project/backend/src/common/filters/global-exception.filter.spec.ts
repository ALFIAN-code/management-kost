import {
  ArgumentsHost,
  UnprocessableEntityException,
} from '@nestjs/common';
import { GlobalExceptionFilter } from './global-exception.filter';

describe('GlobalExceptionFilter', () => {
  const filter = new GlobalExceptionFilter();

  function createHost() {
    const json = jest.fn();
    const status = jest.fn().mockReturnValue({ json });
    const host = {
      switchToHttp: () => ({
        getResponse: () => ({ status }),
      }),
    } as unknown as ArgumentsHost;
    return { host, status, json };
  }

  it('memformat error validasi 422 menjadi amplop seragam', () => {
    const { host, status, json } = createHost();
    const exception = new UnprocessableEntityException({
      message: 'Validasi gagal',
      errors: { email: ['Format email tidak valid'] },
    });

    filter.catch(exception, host);

    expect(status).toHaveBeenCalledWith(422);
    expect(json).toHaveBeenCalledWith({
      status: false,
      message: 'Validasi gagal',
      data: null,
      errors: { email: ['Format email tidak valid'] },
    });
  });

  it('menangani error tak terduga dengan HTTP 500', () => {
    const { host, status, json } = createHost();
    filter.catch(new Error('DB crash'), host);

    expect(status).toHaveBeenCalledWith(500);
    expect(json).toHaveBeenCalledWith({
      status: false,
      message: 'Terjadi kesalahan pada server',
      data: null,
    });
  });
});
