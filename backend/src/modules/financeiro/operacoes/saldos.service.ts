import { Injectable } from '@nestjs/common';
import type { EntityManager } from 'typeorm';
import { CarteiraTransacaoService } from '@/core/carteiras/carteira-transacao.service';
import { Conta } from './entities/conta.entity';
import { Transacao } from './entities/transacao.entity';
import { hoje } from './financeiro.utils';
import { calcularSaldos, ParcelaSaldo } from './saldos.calculos';

@Injectable()
export class SaldosService {
  constructor(private readonly carteira: CarteiraTransacaoService) {}

  saldos(ate?: string) {
    return this.carteira.executar((m) => this.calcular(m, ate));
  }

  /** Para uso dentro de uma transação já aberta pelo CarteiraTransacaoService. */
  async calcular(manager: EntityManager, ate: string = hoje()) {
    const contas = await manager.find(Conta, {
      order: { arquivada: 'ASC', nome: 'ASC' },
    });
    const parcelas = await manager
      .createQueryBuilder(Transacao, 't')
      .select('t.contaOrigemId', 'origem')
      .addSelect('t.contaDestinoId', 'destino')
      .addSelect('SUM(t.valor)::text', 'valor')
      .where('t.data <= :ate', { ate })
      .groupBy('t.contaOrigemId')
      .addGroupBy('t.contaDestinoId')
      .getRawMany<ParcelaSaldo>();
    const resultado = calcularSaldos(contas, parcelas);
    const porId = new Map(contas.map((c) => [c.id, c]));
    return {
      ate,
      saldoTotal: resultado.saldoTotal,
      contas: resultado.contas.map((s) => ({
        ...s,
        tipo: porId.get(s.contaId)!.tipo,
        arquivada: porId.get(s.contaId)!.arquivada,
      })),
    };
  }
}
