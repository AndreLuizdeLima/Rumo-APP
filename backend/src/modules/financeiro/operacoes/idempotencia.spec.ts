import { describe, expect, it } from '@jest/globals';
import { alteradoDepois, mesmoConteudo } from './idempotencia';

describe('mesmoConteudo', () => {
  it('compara apenas os campos informados, tratando undefined como null', () => {
    expect(
      mesmoConteudo(
        { a: '1.00', b: null, c: 'x' },
        { a: '1.00', b: undefined },
      ),
    ).toBe(true);
    expect(mesmoConteudo({ a: '1.00' }, { a: '1.01' })).toBe(false);
    expect(mesmoConteudo({ a: true }, { a: false })).toBe(false);
  });
});

describe('alteradoDepois', () => {
  const atualizado = new Date('2026-12-10T10:00:00.500Z');

  it('sem header não há conflito', () => {
    expect(alteradoDepois(atualizado, undefined)).toBe(false);
  });

  it('ISO com milissegundos compara exatamente', () => {
    expect(alteradoDepois(atualizado, '2026-12-10T10:00:00.500Z')).toBe(false);
    expect(alteradoDepois(atualizado, '2026-12-10T10:00:00.499Z')).toBe(true);
  });

  it('HTTP-date compara com precisão de segundos', () => {
    expect(alteradoDepois(atualizado, 'Thu, 10 Dec 2026 10:00:00 GMT')).toBe(
      false,
    );
    expect(alteradoDepois(atualizado, 'Thu, 10 Dec 2026 09:59:59 GMT')).toBe(
      true,
    );
  });

  it('header inválido gera 400', () => {
    expect(() => alteradoDepois(atualizado, 'ontem')).toThrow(
      'Header If-Unmodified-Since inválido.',
    );
  });
});
