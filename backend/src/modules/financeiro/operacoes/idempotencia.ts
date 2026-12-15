import { ConflictException, BadRequestException } from '@nestjs/common';
import type { EntityManager, EntityTarget, FindOptionsWhere } from 'typeorm';
import { violouUnicidade } from '@/shared/database-errors';
import type { EntidadeCarteira } from './entities/entidade-carteira';

export interface ResultadoCriacao<T> {
  registro: T;
  /** false quando o mesmo id e conteúdo já existiam (resposta 200). */
  criado: boolean;
}

export const CONFLITO_ID = 'Já existe um registro com este id.';

function normalizar(valor: unknown): string | null {
  if (valor === undefined || valor === null) return null;
  if (valor instanceof Date) return valor.toISOString();
  if (typeof valor === 'string') return valor;
  if (typeof valor === 'number' || typeof valor === 'boolean')
    return valor.toString();
  return JSON.stringify(valor);
}

/** Compara os campos informados do registro existente com os dados novos. */
export function mesmoConteudo<T extends object>(
  existente: T,
  dados: Partial<T>,
): boolean {
  return (Object.keys(dados) as (keyof T)[]).every(
    (campo) => normalizar(existente[campo]) === normalizar(dados[campo]),
  );
}

/**
 * Se o id já existe na carteira: mesmo conteúdo → devolve o existente;
 * conteúdo diferente (ou excluído) → 409. Se não existe, chama `criar`.
 */
export async function criarIdempotente<T extends EntidadeCarteira>(
  manager: EntityManager,
  entidade: EntityTarget<T>,
  id: string | undefined,
  conteudo: Partial<T>,
  criar: () => Promise<T>,
): Promise<ResultadoCriacao<T>> {
  if (id) {
    const existente = await manager.findOne(entidade, {
      where: { id } as FindOptionsWhere<T>,
      withDeleted: true,
    });
    if (existente) {
      if (existente.excluidoEm || !mesmoConteudo(existente, conteudo))
        throw new ConflictException(CONFLITO_ID);
      return { registro: existente, criado: false };
    }
  }
  return { registro: await criar(), criado: true };
}

/**
 * Converte violação de unicidade (id usado em outra carteira, invisível pela
 * RLS) em 409 genérico, sem revelar nada.
 */
export async function traduzirConflito<T>(fn: () => Promise<T>): Promise<T> {
  try {
    return await fn();
  } catch (erro) {
    if (violouUnicidade(erro)) throw new ConflictException(CONFLITO_ID);
    throw erro;
  }
}

/**
 * Controle otimista: verdadeiro se o registro mudou depois da data que o app
 * conhecia. Aceita ISO 8601 (precisão de ms) ou HTTP-date (precisão de s).
 */
export function alteradoDepois(
  atualizadoEm: Date,
  ifUnmodifiedSince: string | undefined,
): boolean {
  if (!ifUnmodifiedSince) return false;
  const conhecido = new Date(ifUnmodifiedSince);
  if (Number.isNaN(conhecido.getTime()))
    throw new BadRequestException('Header If-Unmodified-Since inválido.');
  const precisaoMs = /\.\d+/.test(ifUnmodifiedSince);
  return precisaoMs
    ? atualizadoEm.getTime() > conhecido.getTime()
    : Math.floor(atualizadoEm.getTime() / 1000) >
        Math.floor(conhecido.getTime() / 1000);
}

export function conflitoDeEdicao(atual: unknown): ConflictException {
  return new ConflictException({
    statusCode: 409,
    message: 'O registro foi alterado depois da versão conhecida pelo app.',
    atual,
  });
}
