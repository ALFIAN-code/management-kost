import { HealthController } from './health.controller';

describe('HealthController', () => {
  it('mengembalikan status ok', () => {
    const controller = new HealthController();
    const res = controller.check();

    expect(res.service).toBe('kost-management-backend');
    expect(res.status).toBe('ok');
    expect(typeof res.timestamp).toBe('string');
  });
});
