import { BadGatewayException, Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

@Injectable()
export class KeycloakAdminService {
  constructor(private readonly configService: ConfigService) {}

  async createUser(input: {
    email: string;
    name: string;
    password: string;
  }): Promise<string> {
    const baseUrl = this.configService.get<string>(
      'KEYCLOAK_ADMIN_BASE_URL',
      'http://localhost:8080',
    );
    const realm = this.configService.get<string>(
      'KEYCLOAK_REALM',
      'kost-management',
    );
    const clientId = this.configService.get<string>(
      'KEYCLOAK_ADMIN_CLIENT_ID',
      'kost-backend-admin',
    );
    const clientSecret = this.configService.get<string>(
      'KEYCLOAK_ADMIN_CLIENT_SECRET',
      '',
    );

    if (!clientSecret) {
      throw new BadGatewayException(
        'KEYCLOAK_ADMIN_CLIENT_SECRET belum dikonfigurasi',
      );
    }

    const tokenRes = await this.safeFetch(
      `${baseUrl}/realms/${realm}/protocol/openid-connect/token`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams({
          grant_type: 'client_credentials',
          client_id: clientId,
          client_secret: clientSecret,
        }),
      },
    );

    if (!tokenRes.ok) {
      throw new BadGatewayException(
        'Gagal memperoleh token admin Keycloak untuk pembuatan akun staf',
      );
    }

    const tokenJson = (await tokenRes.json()) as { access_token?: string };
    const adminToken = tokenJson.access_token;
    if (!adminToken) {
      throw new BadGatewayException('Token admin Keycloak kosong');
    }

    const [firstName, ...rest] = input.name.trim().split(/\s+/);
    const lastName = rest.join(' ') || '-';

    const createRes = await this.safeFetch(
      `${baseUrl}/admin/realms/${realm}/users`,
      {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${adminToken}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          username: input.email,
          email: input.email,
          firstName,
          lastName,
          enabled: true,
          emailVerified: true,
          credentials: [
            {
              type: 'password',
              value: input.password,
              temporary: false,
            },
          ],
        }),
      },
    );

    if (!createRes.ok) {
      const errText = await createRes.text();
      throw new BadGatewayException(
        `Keycloak menolak pembuatan user (${createRes.status}): ${errText}`,
      );
    }

    const location = createRes.headers.get('location') ?? '';
    const keycloakSub = location.split('/').pop();
    if (!keycloakSub) {
      throw new BadGatewayException(
        'Keycloak tidak mengembalikan ID user pada header Location',
      );
    }

    return keycloakSub;
  }

  private async safeFetch(url: string, init: RequestInit): Promise<Response> {
    try {
      return await fetch(url, init);
    } catch (error) {
      throw new BadGatewayException(
        `Tidak dapat menghubungi Keycloak Admin API: ${error instanceof Error ? error.message : String(error)}`,
      );
    }
  }
}
