import { Injectable, InternalServerErrorException } from '@nestjs/common';
import { DataSource, EntityManager } from 'typeorm';
import { CarteiraContexto } from './carteira-contexto';

/**
 * Único ponto de acesso às tabelas financeiras. Abre uma transação e define
 * `app.carteira_id` para que as policies de RLS do PostgreSQL filtrem as linhas.
 */
@Injectable()
export class CarteiraTransacaoService {
  constructor(
    private readonly dataSource: DataSource,
    private readonly contexto: CarteiraContexto,
  ) {}

  executar<T>(fn: (manager: EntityManager) => Promise<T>): Promise<T> {
    const carteiraId = this.contexto.carteiraId;
    if (!carteiraId)
      throw new InternalServerErrorException(
        'Carteira não definida no contexto.',
      );
    return this.executarNaCarteira(carteiraId, fn);
  }

  /** Para fluxos fora de uma requisição com CarteiraGuard (ex.: cadastro). */
  executarNaCarteira<T>(
    carteiraId: string,
    fn: (manager: EntityManager) => Promise<T>,
  ): Promise<T> {
    return this.dataSource.transaction(async (manager) => {
      await CarteiraTransacaoService.definirCarteira(manager, carteiraId);
      return fn(manager);
    });
  }

  static async definirCarteira(manager: EntityManager, carteiraId: string) {
    await manager.query(`SELECT set_config('app.carteira_id', $1, true)`, [
      carteiraId,
    ]);
  }
}
