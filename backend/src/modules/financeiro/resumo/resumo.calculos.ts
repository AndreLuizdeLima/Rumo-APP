import Big from 'big.js';
import dayjs from 'dayjs';
import { dinheiro } from '@/modules/financeiro/operacoes/financeiro.utils';

export interface Periodo {
  inicio: string;
  fim: string;
}

export interface LinhaGasto {
  categoriaId: string | null;
  nome: string | null;
  cor: string | null;
  icone: string | null;
  valor: string;
}

export interface GastoCategoria extends LinhaGasto {
  percentual: string;
}

export function intervaloCompetencia(competencia: string): Periodo {
  const inicio = dayjs(`${competencia}-01`);
  return {
    inicio: inicio.format('YYYY-MM-DD'),
    fim: inicio.endOf('month').format('YYYY-MM-DD'),
  };
}

export function competenciaAnterior(competencia: string): string {
  return dayjs(`${competencia}-01`).subtract(1, 'month').format('YYYY-MM');
}

/** Variação percentual com 2 casas; null quando o valor anterior é zero. */
export function variacaoPercentual(
  atual: string,
  anterior: string,
): string | null {
  const base = new Big(anterior);
  if (base.eq(0)) return null;
  return new Big(atual)
    .minus(base)
    .div(base)
    .times(100)
    .toFixed(2, Big.roundHalfUp);
}

export function percentualDe(parte: string, total: string): string {
  const t = new Big(total);
  if (t.eq(0)) return '0.00';
  return new Big(parte).div(t).times(100).toFixed(2, Big.roundHalfUp);
}

export function totaisPorTipo(linhas: { tipo: string; total: string }[]) {
  const total = (tipo: string) =>
    dinheiro(linhas.find((l) => l.tipo === tipo)?.total ?? '0');
  return { entradas: total('ENTRADA'), saidas: total('SAIDA') };
}

/** Ordena por valor (desc) e calcula a participação de cada categoria. */
export function montarGastosPorCategoria(
  linhas: LinhaGasto[],
): GastoCategoria[] {
  const total = linhas.reduce((s, l) => s.plus(l.valor), new Big(0)).toString();
  return linhas
    .map((l) => ({
      ...l,
      nome: l.nome ?? 'Sem categoria',
      valor: dinheiro(l.valor),
      percentual: percentualDe(l.valor, total),
    }))
    .sort((a, b) => new Big(b.valor).cmp(a.valor));
}
