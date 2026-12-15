import { QueryFailedError } from 'typeorm';

/** Código SQLSTATE do PostgreSQL para violação de unicidade. */
export function violouUnicidade(erro: unknown): boolean {
  return (
    erro instanceof QueryFailedError &&
    (erro.driverError as { code?: string } | undefined)?.code === '23505'
  );
}
