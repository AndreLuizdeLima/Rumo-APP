import { afterEach, describe, expect, it, jest } from '@jest/globals';
import { dinheiro, hoje, VALOR_MAXIMO } from './financeiro.utils';

describe('dinheiro', () => {
  it.each([
    ['0', '0.00'],
    ['1', '1.00'],
    ['0.005', '0.01'],
    ['2.675', '2.68'],
    ['1.004', '1.00'],
    ['10.1', '10.10'],
  ])('normaliza %s para %s com half-up', (entrada, esperado) => {
    expect(dinheiro(entrada)).toBe(esperado);
  });

  it('aceita o limite e rejeita acima dele', () => {
    expect(dinheiro(VALOR_MAXIMO)).toBe(VALOR_MAXIMO);
    expect(() => dinheiro('100000000000000000.00')).toThrow(
      'Valor monetário fora do limite.',
    );
  });

  it('rejeita negativos e texto inválido', () => {
    expect(() => dinheiro('-0.01')).toThrow('fora do limite');
    expect(() => dinheiro('abc')).toThrow('Valor monetário inválido.');
  });
});

describe('hoje', () => {
  afterEach(() => jest.useRealTimers());

  it('usa o fuso de America/Sao_Paulo por padrão', () => {
    // 02:00 UTC de 01/01 ainda é 31/12 em São Paulo (UTC-3).
    expect(hoje(new Date('2027-01-01T02:00:00Z'))).toBe('2026-12-31');
    expect(hoje(new Date('2027-01-01T03:00:00Z'))).toBe('2027-01-01');
  });
});
