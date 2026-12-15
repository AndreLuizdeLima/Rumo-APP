import {
  BadRequestException,
  CanActivate,
  ExecutionContext,
  Injectable,
  NotFoundException,
  UnauthorizedException,
} from '@nestjs/common';
import type { Request } from 'express';
import { isUUID } from 'class-validator';
import { CarteiraContexto } from './carteira-contexto';
import { CarteirasService } from './carteiras.service';

export const CARTEIRA_HEADER = 'x-carteira-id';

/**
 * Define a carteira ativa da requisição. Deve vir depois do JwtAuthGuard.
 * Quando o usuário não é membro, responde 404 para não revelar a existência.
 */
@Injectable()
export class CarteiraGuard implements CanActivate {
  constructor(
    private readonly carteiras: CarteirasService,
    private readonly contexto: CarteiraContexto,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const usuarioId = this.contexto.usuarioId;
    if (!usuarioId)
      throw new UnauthorizedException('Token de acesso não informado.');

    const request = context.switchToHttp().getRequest<Request>();
    const header = request.headers[CARTEIRA_HEADER];
    const informada = Array.isArray(header) ? header[0] : header;

    let carteiraId: string;
    if (informada) {
      if (
        !isUUID(informada) ||
        !(await this.carteiras.papelNaCarteira(usuarioId, informada))
      )
        throw new NotFoundException('Carteira não encontrada.');
      carteiraId = informada;
    } else {
      const proprias = await this.carteiras.carteirasComoDono(usuarioId);
      if (!proprias.length)
        throw new NotFoundException('Carteira não encontrada.');
      if (proprias.length > 1)
        throw new BadRequestException(
          'Informe a carteira no header X-Carteira-Id.',
        );
      carteiraId = proprias[0];
    }

    this.contexto.definirCarteira(carteiraId);
    return true;
  }
}
