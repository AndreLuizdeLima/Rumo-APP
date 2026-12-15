import { IsOptional, Matches } from 'class-validator';
import { REGEX_DATA } from '../financeiro.utils';

export class SaldosQueryDto {
  @IsOptional()
  @Matches(REGEX_DATA, { message: 'ate deve ser YYYY-MM-DD.' })
  ate?: string;
}
