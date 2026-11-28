import {
  CanActivate,
  ExecutionContext,
  Inject,
  Injectable,
  Optional,
  UnauthorizedException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Reflector } from '@nestjs/core';
import * as jwt from 'jsonwebtoken';
import jwksRsa from 'jwks-rsa';
import { IS_PUBLIC_KEY } from '../../common/decorators/public.decorator';
import {
  AUTH_QUERY_PORT,
  type AuthQueryPort,
  type AuthenticatedUser,
  type KeycloakTokenClaims,
} from '../ports/query-gateway.port';

@Injectable()
export class JwtAuthGuard implements CanActivate {
  private jwksClientInstance?: jwksRsa.JwksClient;

  constructor(
    private readonly reflector: Reflector,
    private readonly configService: ConfigService,
    @Optional()
    @Inject(AUTH_QUERY_PORT)
    private readonly authQueryPort?: AuthQueryPort,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const isPublic = this.reflector.getAllAndOverride<boolean>(IS_PUBLIC_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (isPublic) {
      return true;
    }

    const request = context.switchToHttp().getRequest<{
      headers: Record<string, string | undefined>;
      user?: AuthenticatedUser;
    }>();

    const authHeader = request.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      throw new UnauthorizedException('Token autentikasi tidak ditemukan');
    }

    const token = authHeader.slice(7).trim();
    if (!token) {
      throw new UnauthorizedException('Token autentikasi kosong');
    }

    const claims = await this.verifyToken(token);
    if (!this.authQueryPort) {
      throw new UnauthorizedException('Layanan autentikasi belum tersedia');
    }

    request.user = await this.authQueryPort.findOrCreateFromKeycloak(claims);
    return true;
  }

  private getJwksClient(): jwksRsa.JwksClient {
    if (!this.jwksClientInstance) {
      const jwksUri =
        this.configService.get<string>('KEYCLOAK_JWKS_URI') ??
        'http://localhost:8080/realms/kost-management/protocol/openid-connect/certs';
      this.jwksClientInstance = jwksRsa({
        jwksUri,
        cache: true,
        cacheMaxAge: 600_000,
        rateLimit: true,
      });
    }
    return this.jwksClientInstance;
  }

  private async verifyToken(token: string): Promise<KeycloakTokenClaims> {
    const issuer = this.configService.get<string>('KEYCLOAK_ISSUER_URL');
    const client = this.getJwksClient();

    return new Promise((resolve, reject) => {
      const getKey: jwt.GetPublicKeyOrSecret = (header, callback) => {
        if (!header.kid) {
          callback(new Error('Token header tidak memiliki kid'));
          return;
        }
        client.getSigningKey(header.kid, (err, key) => {
          if (err || !key) {
            callback(err ?? new Error('Signing key tidak ditemukan'));
            return;
          }
          callback(null, key.getPublicKey());
        });
      };

      jwt.verify(
        token,
        getKey,
        {
          algorithms: ['RS256'],
          ...(issuer ? { issuer } : {}),
        },
        (err, decoded) => {
          if (err || !decoded || typeof decoded === 'string') {
            reject(
              new UnauthorizedException(
                'Token autentikasi tidak valid atau kedaluwarsa',
              ),
            );
            return;
          }
          const payload = decoded as jwt.JwtPayload;
          if (!payload.sub) {
            reject(new UnauthorizedException('Token tidak memuat klaim sub'));
            return;
          }
          resolve({
            sub: payload.sub,
            email:
              typeof payload.email === 'string' ? payload.email : undefined,
            name: typeof payload.name === 'string' ? payload.name : undefined,
            preferred_username:
              typeof payload.preferred_username === 'string'
                ? payload.preferred_username
                : undefined,
          });
        },
      );
    });
  }
}
