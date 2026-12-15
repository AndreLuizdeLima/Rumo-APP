import { BadRequestException, Injectable } from '@nestjs/common';
import type { EntityManager } from 'typeorm';
import { Categoria } from './entities/categoria.entity';
import { Conta } from './entities/conta.entity';
import { TipoCategoria } from './financeiro.enums';

/**
 * Validações de referência feitas dentro da transação com lock (FOR SHARE),
 * para que a conta/categoria não seja excluída ou arquivada no meio da operação.
 */
@Injectable()
export class FinanceiroValidacoesService {
  async contaAtiva(manager: EntityManager, id: string): Promise<Conta> {
    const conta = await manager.findOne(Conta, {
      where: { id },
      lock: { mode: 'pessimistic_read' },
    });
    if (!conta) throw new BadRequestException('Conta não encontrada.');
    if (conta.arquivada) throw new BadRequestException('Conta arquivada.');
    return conta;
  }

  async categoriaAtiva(
    manager: EntityManager,
    id: string,
    tipoEsperado?: TipoCategoria | null,
  ): Promise<Categoria> {
    const categoria = await manager.findOne(Categoria, {
      where: { id },
      lock: { mode: 'pessimistic_read' },
    });
    if (!categoria) throw new BadRequestException('Categoria não encontrada.');
    if (categoria.arquivada)
      throw new BadRequestException('Categoria arquivada.');
    if (tipoEsperado && categoria.tipo !== tipoEsperado)
      throw new BadRequestException(
        `Categoria incompatível: esperado tipo ${tipoEsperado}.`,
      );
    return categoria;
  }
}
