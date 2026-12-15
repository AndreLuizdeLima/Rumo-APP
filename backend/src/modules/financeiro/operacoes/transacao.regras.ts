import { BadRequestException } from '@nestjs/common';
import {
  OrigemTransacao,
  TipoCategoria,
  TipoTransacao,
} from './financeiro.enums';

export interface EstruturaTransacao {
  tipo: TipoTransacao;
  origem: OrigemTransacao;
  data: string;
  contaOrigemId: string | null;
  contaDestinoId: string | null;
  categoriaId: string | null;
}

/** Tipo de categoria compatível com o tipo da transação (null: sem categoria). */
export function tipoCategoriaEsperado(
  tipo: TipoTransacao,
): TipoCategoria | null {
  if (tipo === TipoTransacao.ENTRADA) return TipoCategoria.RECEITA;
  if (tipo === TipoTransacao.SAIDA) return TipoCategoria.DESPESA;
  return null;
}

/** Regras que não dependem do banco. Espelham as check constraints. */
export function validarEstruturaTransacao(
  t: EstruturaTransacao,
  dataHoje: string,
): void {
  const erro = (mensagem: string) => new BadRequestException(mensagem);

  if (t.data > dataHoje) throw erro('A data da transação não pode ser futura.');

  switch (t.tipo) {
    case TipoTransacao.ENTRADA:
      if (!t.contaDestinoId || t.contaOrigemId)
        throw erro('Entrada exige apenas a conta de destino.');
      break;
    case TipoTransacao.SAIDA:
      if (!t.contaOrigemId || t.contaDestinoId)
        throw erro('Saída exige apenas a conta de origem.');
      break;
    case TipoTransacao.TRANSFERENCIA:
      if (!t.contaOrigemId || !t.contaDestinoId)
        throw erro('Transferência exige conta de origem e de destino.');
      if (t.contaOrigemId === t.contaDestinoId)
        throw erro('Transferência exige contas diferentes.');
      if (t.categoriaId) throw erro('Transferência não tem categoria.');
      break;
  }

  if (
    t.tipo !== TipoTransacao.TRANSFERENCIA &&
    t.origem === OrigemTransacao.MANUAL &&
    !t.categoriaId
  )
    throw erro('Entradas e saídas manuais exigem categoria.');
}
