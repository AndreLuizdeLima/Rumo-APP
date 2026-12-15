import { Injectable } from '@nestjs/common';
import { CarteiraTransacaoService } from '@/core/carteiras/carteira-transacao.service';
import { Transacao } from '@/modules/financeiro/operacoes/entities/transacao.entity';
import { hoje } from '@/modules/financeiro/operacoes/financeiro.utils';
import { SaldosService } from '@/modules/financeiro/operacoes/saldos.service';
import {
  competenciaAnterior,
  intervaloCompetencia,
  LinhaGasto,
  montarGastosPorCategoria,
  totaisPorTipo,
  variacaoPercentual,
} from './resumo.calculos';
import { SQL_GASTOS_POR_CATEGORIA, SQL_TOTAIS_PERIODO } from './resumo.sql';

@Injectable()
export class ResumoService {
  constructor(
    private readonly carteira: CarteiraTransacaoService,
    private readonly saldos: SaldosService,
  ) {}

  resumo(competencia: string = hoje().slice(0, 7)) {
    const atual = intervaloCompetencia(competencia);
    const anterior = intervaloCompetencia(competenciaAnterior(competencia));

    return this.carteira.executar(async (m) => {
      const totais = async (p: typeof atual) =>
        totaisPorTipo(
          await m.query<{ tipo: string; total: string }[]>(SQL_TOTAIS_PERIODO, [
            p.inicio,
            p.fim,
          ]),
        );
      const doMes = await totais(atual);
      const doAnterior = await totais(anterior);
      const gastos = await m.query<LinhaGasto[]>(SQL_GASTOS_POR_CATEGORIA, [
        atual.inicio,
        atual.fim,
      ]);
      const { saldoTotal } = await this.saldos.calcular(m);
      const ultimasTransacoes = await m.find(Transacao, {
        order: { data: 'DESC', criadoEm: 'DESC', id: 'DESC' },
        take: 5,
      });

      return {
        competencia,
        saldoTotal,
        entradasMes: doMes.entradas,
        saidasMes: doMes.saidas,
        entradasMesAnterior: doAnterior.entradas,
        saidasMesAnterior: doAnterior.saidas,
        variacao: {
          entradas: variacaoPercentual(doMes.entradas, doAnterior.entradas),
          saidas: variacaoPercentual(doMes.saidas, doAnterior.saidas),
        },
        gastosPorCategoria: montarGastosPorCategoria(gastos),
        ultimasTransacoes,
      };
    });
  }
}
