import { Injectable } from '@nestjs/common';
import { ClsService } from 'nestjs-cls';
import type { ContextoRequisicao } from '@/shared/contexto';

/** Leitura e escrita do contexto da requisição (usuário e carteira ativos). */
@Injectable()
export class CarteiraContexto {
  constructor(private readonly cls: ClsService<ContextoRequisicao>) {}

  definirUsuario(usuarioId: string) {
    this.cls.set('usuarioId', usuarioId);
  }

  definirCarteira(carteiraId: string) {
    this.cls.set('carteiraId', carteiraId);
  }

  get usuarioId(): string | undefined {
    return this.cls.isActive() ? this.cls.get('usuarioId') : undefined;
  }

  get carteiraId(): string | undefined {
    return this.cls.isActive() ? this.cls.get('carteiraId') : undefined;
  }
}
