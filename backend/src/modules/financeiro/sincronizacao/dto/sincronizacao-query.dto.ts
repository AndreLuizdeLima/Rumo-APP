import { IsISO8601, IsOptional } from 'class-validator';

export class SincronizacaoQueryDto {
  /** Timestamp ISO 8601. Sem ele, retorna tudo (primeira carga). */
  @IsOptional()
  @IsISO8601({ strict: true })
  desde?: string;
}
