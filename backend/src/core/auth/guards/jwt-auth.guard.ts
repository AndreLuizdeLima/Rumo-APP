import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import type { Request } from 'express';
import { DataSource } from 'typeorm';
import { CarteiraContexto } from '@/core/carteiras/carteira-contexto';
import { User } from '@/core/users/entities/user.entity';
import { TokenPayLoadDto } from '../dto/token-payload.dto';

export type AuthenticatedRequest = Request & {
  user?: TokenPayLoadDto;
};

@Injectable()
export class JwtAuthGuard implements CanActivate {
  constructor(
    private readonly jwtService: JwtService,
    private readonly contexto: CarteiraContexto,
    private readonly dataSource: DataSource,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const accessToken = this.extractAccessToken(request);

    if (!accessToken) {
      throw new UnauthorizedException('Token de acesso não informado.');
    }

    let payload: TokenPayLoadDto;
    try {
      payload = await this.jwtService.verifyAsync<TokenPayLoadDto>(accessToken);
    } catch {
      throw new UnauthorizedException('Token de acesso inválido.');
    }
    if (payload.tokenType !== 'access') {
      throw new UnauthorizedException('Token de acesso inválido.');
    }
    const ativo = await this.dataSource.getRepository(User).existsBy({
      id: payload.sub,
      isActive: true,
    });
    if (!ativo) throw new UnauthorizedException('Sessão inválida.');

    request.user = payload;
    this.contexto.definirUsuario(payload.sub);
    return true;
  }

  private extractAccessToken(request: Request): string | undefined {
    const authorization = request.headers.authorization;
    if (!authorization) return undefined;

    const [scheme, token, ...additionalParts] = authorization
      .trim()
      .split(/\s+/);

    if (scheme?.toLowerCase() !== 'bearer' || !token || additionalParts.length)
      return undefined;

    return token;
  }
}
