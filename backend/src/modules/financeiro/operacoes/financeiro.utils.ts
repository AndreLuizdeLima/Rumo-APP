import { BadRequestException } from '@nestjs/common';
import Big from 'big.js';
import financeiroConfig from '@/config/financeiro.config';

export const VALOR_MAXIMO = '99999999999999999.99';
export const REGEX_DINHEIRO = /^(?:0|[1-9]\d{0,16})(?:\.\d{1,2})?$/;
export const REGEX_DATA = /^\d{4}-\d{2}-\d{2}$/;
export const REGEX_COMPETENCIA = /^\d{4}-(0[1-9]|1[0-2])$/;
export const REGEX_COR = /^#[0-9A-Fa-f]{6}$/;

/** Data de hoje (YYYY-MM-DD) no fuso de FINANCEIRO_TIMEZONE. */
export function hoje(agora: Date = new Date()): string {
  const parts = new Intl.DateTimeFormat('en-CA', {
    timeZone: financeiroConfig().timezone,
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).formatToParts(agora);
  const get = (key: string) => parts.find((p) => p.type === key)!.value;
  return `${get('year')}-${get('month')}-${get('day')}`;
}

/** Normaliza um valor monetário: 2 casas com arredondamento half-up. */
export function dinheiro(valor: string | Big): string {
  let n: Big;
  try {
    n = new Big(valor);
  } catch {
    throw new BadRequestException('Valor monetário inválido.');
  }
  if (n.lt(0) || n.gt(VALOR_MAXIMO))
    throw new BadRequestException('Valor monetário fora do limite.');
  return n.toFixed(2, Big.roundHalfUp);
}
