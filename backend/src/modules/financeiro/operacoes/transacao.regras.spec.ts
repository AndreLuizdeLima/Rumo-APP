import { describe, expect, it } from '@jest/globals';
import {
  OrigemTransacao,
  TipoCategoria,
  TipoTransacao,
} from './financeiro.enums';
import {
  EstruturaTransacao,
  tipoCategoriaEsperado,
  validarEstruturaTransacao,
} from './transacao.regras';

const HOJE = '2026-12-14';
const base: EstruturaTransacao = {
  tipo: TipoTransacao.SAIDA,
  origem: OrigemTransacao.MANUAL,
  data: HOJE,
  contaOrigemId: 'a',
  contaDestinoId: null,
  categoriaId: 'c',
};
const validar = (dados: Partial<EstruturaTransacao>) => () =>
  validarEstruturaTransacao({ ...base, ...dados }, HOJE);

describe('validarEstruturaTransacao', () => {
  it('aceita saída com origem e categoria', () => {
    expect(validar({})).not.toThrow();
  });

  it('entrada exige só destino', () => {
    expect(
      validar({
        tipo: TipoTransacao.ENTRADA,
        contaOrigemId: null,
        contaDestinoId: 'b',
      }),
    ).not.toThrow();
    expect(
      validar({ tipo: TipoTransacao.ENTRADA, contaDestinoId: 'b' }),
    ).toThrow('Entrada exige apenas a conta de destino.');
    expect(
      validar({ tipo: TipoTransacao.ENTRADA, contaOrigemId: null }),
    ).toThrow('Entrada exige apenas a conta de destino.');
  });

  it('saída exige só origem', () => {
    expect(validar({ contaDestinoId: 'b' })).toThrow(
      'Saída exige apenas a conta de origem.',
    );
    expect(validar({ contaOrigemId: null })).toThrow(
      'Saída exige apenas a conta de origem.',
    );
  });

  it('transferência exige contas diferentes e sem categoria', () => {
    const t = {
      tipo: TipoTransacao.TRANSFERENCIA,
      contaDestinoId: 'b',
      categoriaId: null,
    };
    expect(validar(t)).not.toThrow();
    expect(validar({ ...t, contaDestinoId: 'a' })).toThrow('contas diferentes');
    expect(validar({ ...t, contaDestinoId: null })).toThrow(
      'origem e de destino',
    );
    expect(validar({ ...t, categoriaId: 'c' })).toThrow(
      'Transferência não tem categoria.',
    );
  });

  it('entrada e saída manuais exigem categoria; saldo inicial e ajuste não', () => {
    expect(validar({ categoriaId: null })).toThrow('exigem categoria');
    expect(
      validar({ categoriaId: null, origem: OrigemTransacao.AJUSTE }),
    ).not.toThrow();
    expect(
      validar({
        tipo: TipoTransacao.ENTRADA,
        origem: OrigemTransacao.SALDO_INICIAL,
        contaOrigemId: null,
        contaDestinoId: 'b',
        categoriaId: null,
      }),
    ).not.toThrow();
  });

  it('não aceita data futura, mas aceita hoje', () => {
    expect(validar({ data: '2026-12-15' })).toThrow('não pode ser futura');
    expect(validar({ data: HOJE })).not.toThrow();
  });
});

describe('tipoCategoriaEsperado', () => {
  it('mapeia entrada → receita, saída → despesa, transferência → nenhuma', () => {
    expect(tipoCategoriaEsperado(TipoTransacao.ENTRADA)).toBe(
      TipoCategoria.RECEITA,
    );
    expect(tipoCategoriaEsperado(TipoTransacao.SAIDA)).toBe(
      TipoCategoria.DESPESA,
    );
    expect(tipoCategoriaEsperado(TipoTransacao.TRANSFERENCIA)).toBeNull();
  });
});
