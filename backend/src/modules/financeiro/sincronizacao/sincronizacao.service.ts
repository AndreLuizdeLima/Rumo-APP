import { Injectable } from '@nestjs/common';
import type { EntityManager, EntityTarget } from 'typeorm';
import { CarteiraTransacaoService } from '@/core/carteiras/carteira-transacao.service';
import { Categoria } from '@/modules/financeiro/operacoes/entities/categoria.entity';
import { Conta } from '@/modules/financeiro/operacoes/entities/conta.entity';
import type { EntidadeCarteira } from '@/modules/financeiro/operacoes/entities/entidade-carteira';
import { Transacao } from '@/modules/financeiro/operacoes/entities/transacao.entity';

export const LIMITE_POR_TIPO = 5000;

export type RegistroSincronizado<T> = T | { id: string; excluidoEm: Date };

@Injectable()
export class SincronizacaoService {
  constructor(private readonly carteira: CarteiraTransacaoService) {}

  sincronizar(desde?: string) {
    const corte = desde ? new Date(desde) : undefined;
    return this.carteira.executar(async (m) => {
      const [{ agora }] = await m.query<{ agora: Date }[]>(
        'SELECT now() AS "agora"',
      );
      const contas = await this.alterados(m, Conta, corte);
      const categorias = await this.alterados(m, Categoria, corte);
      const transacoes = await this.alterados(m, Transacao, corte);
      return {
        servidorEm: agora,
        temMais: contas.temMais || categorias.temMais || transacoes.temMais,
        contas: contas.registros,
        categorias: categorias.registros,
        transacoes: transacoes.registros,
      };
    });
  }

  /**
   * Registros com `atualizadoEm > desde` (o soft delete também atualiza
   * `atualizadoEm`). Excluídos vêm só com `{ id, excluidoEm }`.
   */
  private async alterados<T extends EntidadeCarteira>(
    m: EntityManager,
    entidade: EntityTarget<T>,
    desde?: Date,
  ): Promise<{ registros: RegistroSincronizado<T>[]; temMais: boolean }> {
    const q = m
      .createQueryBuilder(entidade, 'e')
      .withDeleted()
      .orderBy('e.atualizadoEm', 'ASC')
      .addOrderBy('e.id', 'ASC')
      .take(LIMITE_POR_TIPO + 1);
    if (desde) q.where('e.atualizadoEm > :desde', { desde });
    else q.where('e.excluidoEm IS NULL');
    const linhas = await q.getMany();
    const temMais = linhas.length > LIMITE_POR_TIPO;
    return {
      temMais,
      registros: linhas
        .slice(0, LIMITE_POR_TIPO)
        .map((r) =>
          r.excluidoEm ? { id: r.id, excluidoEm: r.excluidoEm } : r,
        ),
    };
  }
}
