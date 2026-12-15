import { HttpStatus } from '@nestjs/common';
import type { Response } from 'express';

/** POST idempotente: 201 quando criou, 200 quando o registro já existia. */
export function responderCriacao<T>(
  res: Response,
  resultado: { registro: T; criado: boolean },
): T {
  res.status(resultado.criado ? HttpStatus.CREATED : HttpStatus.OK);
  return resultado.registro;
}
