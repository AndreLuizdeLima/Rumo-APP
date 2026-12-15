import { describe, expect, it } from '@jest/globals';
import {
  competenciaAnterior,
  intervaloCompetencia,
  montarGastosPorCategoria,
  percentualDe,
  totaisPorTipo,
  variacaoPercentual,
} from './resumo.calculos';

describe('competências', () => {
  it('calcula início e fim do mês, inclusive fevereiro bissexto', () => {
    expect(intervaloCompetencia('2026-12')).toEqual({
      inicio: '2026-12-01',
      fim: '2026-12-31',
    });
    expect(intervaloCompetencia('2028-02').fim).toBe('2028-02-29');
    expect(intervaloCompetencia('2027-02').fim).toBe('2027-02-28');
  });

  it('volta um mês, virando o ano', () => {
    expect(competenciaAnterior('2026-12')).toBe('2026-11');
    expect(competenciaAnterior('2027-01')).toBe('2026-12');
  });
});

describe('variacaoPercentual', () => {
  it('é null quando o mês anterior é zero', () => {
    expect(variacaoPercentual('100.00', '0.00')).toBeNull();
  });

  it('calcula aumento, queda e estabilidade com 2 casas', () => {
    expect(variacaoPercentual('150.00', '100.00')).toBe('50.00');
    expect(variacaoPercentual('0.00', '100.00')).toBe('-100.00');
    expect(variacaoPercentual('100.00', '100.00')).toBe('0.00');
    expect(variacaoPercentual('1.00', '3.00')).toBe('-66.67');
  });
});

describe('totais e gastos', () => {
  it('assume zero para tipos sem linha', () => {
    expect(totaisPorTipo([{ tipo: 'SAIDA', total: '10.5' }])).toEqual({
      entradas: '0.00',
      saidas: '10.50',
    });
  });

  it('percentual de total zero é zero', () => {
    expect(percentualDe('0', '0')).toBe('0.00');
  });

  it('ordena por valor e calcula a participação', () => {
    const gastos = montarGastosPorCategoria([
      { categoriaId: 'a', nome: 'Lazer', cor: null, icone: null, valor: '25' },
      { categoriaId: null, nome: null, cor: null, icone: null, valor: '5' },
      {
        categoriaId: 'b',
        nome: 'Alimentação',
        cor: null,
        icone: null,
        valor: '70',
      },
    ]);
    expect(gastos.map((g) => [g.nome, g.valor, g.percentual])).toEqual([
      ['Alimentação', '70.00', '70.00'],
      ['Lazer', '25.00', '25.00'],
      ['Sem categoria', '5.00', '5.00'],
    ]);
  });
});
