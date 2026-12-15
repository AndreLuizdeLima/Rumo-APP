import Big from 'big.js';
import { dinheiro } from './financeiro.utils';

export interface ParcelaSaldo {
  origem: string | null;
  destino: string | null;
  valor: string;
}

export interface ContaParaSaldo {
  id: string;
  nome: string;
  incluirNoSaldoTotal: boolean;
}

export interface SaldoConta {
  contaId: string;
  nome: string;
  incluirNoSaldoTotal: boolean;
  saldo: string;
}

/**
 * Saldo por conta a partir dos totais agregados por (origem, destino), e o
 * saldo total somando só as contas com `incluirNoSaldoTotal`.
 */
export function calcularSaldos(
  contas: ContaParaSaldo[],
  parcelas: ParcelaSaldo[],
): { contas: SaldoConta[]; saldoTotal: string } {
  const saldos = new Map(contas.map((c) => [c.id, new Big(0)]));
  for (const p of parcelas) {
    const valor = new Big(dinheiro(p.valor));
    if (p.origem && saldos.has(p.origem))
      saldos.set(p.origem, saldos.get(p.origem)!.minus(valor));
    if (p.destino && saldos.has(p.destino))
      saldos.set(p.destino, saldos.get(p.destino)!.plus(valor));
  }
  let total = new Big(0);
  const resultado = contas.map((c) => {
    const saldo = saldos.get(c.id)!;
    if (c.incluirNoSaldoTotal) total = total.plus(saldo);
    return {
      contaId: c.id,
      nome: c.nome,
      incluirNoSaldoTotal: c.incluirNoSaldoTotal,
      saldo: saldo.toFixed(2, Big.roundHalfUp),
    };
  });
  return { contas: resultado, saldoTotal: total.toFixed(2, Big.roundHalfUp) };
}
