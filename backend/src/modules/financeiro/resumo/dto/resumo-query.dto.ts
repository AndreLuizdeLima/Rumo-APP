import { IsOptional, Matches } from 'class-validator';
import { REGEX_COMPETENCIA } from '@/modules/financeiro/operacoes/financeiro.utils';

export class ResumoQueryDto {
  /** YYYY-MM. Padrão: mês atual. */
  @IsOptional()
  @Matches(REGEX_COMPETENCIA, { message: 'competencia deve ser YYYY-MM.' })
  competencia?: string;
}
