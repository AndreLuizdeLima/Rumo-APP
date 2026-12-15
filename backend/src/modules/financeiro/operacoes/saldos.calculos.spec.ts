import { describe, expect, it } from '@jest/globals';
import { calcularSaldos } from './saldos.calculos';

const contas = [
  { id: 'a', nome: 'Banco', incluirNoSaldoTotal: true },
  { id: 'b', nome: 'Dinheiro', incluirNoSaldoTotal: true },
  { id: 'c', nome: 'Investimento', incluirNoSaldoTotal: false },
];

describe('calcularSaldos', () => {
  it('retorna zero sem transações', () => {
    const r = calcularSaldos(contas, []);
    expect(r.saldoTotal).toBe('0.00');
    expect(r.contas.map((c) => c.saldo)).toEqual(['0.00', '0.00', '0.00']);
  });

  it('soma entradas e desconta saídas com precisão decimal', () => {
    const r = calcularSaldos(contas, [
      { origem: null, destino: 'a', valor: '0.30' },
      { origem: 'a', destino: null, valor: '0.10' },
    ]);
    expect(r.contas[0].saldo).toBe('0.20');
  });

  it('transferência preserva o total', () => {
    const r = calcularSaldos(contas, [
      { origem: null, destino: 'a', valor: '1000.00' },
      { origem: 'a', destino: 'b', valor: '300.00' },
    ]);
    expect(r.contas.map((c) => c.saldo)).toEqual(['700.00', '300.00', '0.00']);
    expect(r.saldoTotal).toBe('1000.00');
  });

  it('não soma no total as contas fora do saldo total', () => {
    const r = calcularSaldos(contas, [
      { origem: null, destino: 'a', valor: '10.00' },
      { origem: 'a', destino: 'c', valor: '4.00' },
    ]);
    expect(r.contas[2].saldo).toBe('4.00');
    expect(r.saldoTotal).toBe('6.00');
  });

  it('permite saldo negativo', () => {
    const r = calcularSaldos(contas, [
      { origem: 'b', destino: null, valor: '25.50' },
    ]);
    expect(r.contas[1].saldo).toBe('-25.50');
    expect(r.saldoTotal).toBe('-25.50');
  });
});
