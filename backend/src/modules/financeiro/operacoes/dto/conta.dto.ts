import { OmitType, PartialType } from '@nestjs/mapped-types';
import {
  IsBoolean,
  IsEnum,
  IsNotEmpty,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
} from 'class-validator';
import { TipoConta } from '../financeiro.enums';
import { REGEX_COR, REGEX_DATA, REGEX_DINHEIRO } from '../financeiro.utils';
import { CriacaoBaseDto } from './criacao-base.dto';

export class CriarContaDto extends CriacaoBaseDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  nome!: string;

  @IsEnum(TipoConta)
  tipo!: TipoConta;

  @IsOptional()
  @Matches(REGEX_COR, { message: 'cor deve ser hexadecimal (#RRGGBB).' })
  cor?: string;

  @IsOptional()
  @IsString()
  @MaxLength(50)
  icone?: string;

  @IsOptional()
  @IsBoolean()
  incluirNoSaldoTotal?: boolean;

  @IsOptional()
  @Matches(/^\d{3}$/, { message: 'Código do banco deve ter 3 dígitos.' })
  bancoCodigo?: string | null;

  @IsOptional()
  @IsString()
  @MaxLength(100)
  bancoNome?: string | null;

  /** Gera uma transação SALDO_INICIAL quando maior que zero. */
  @IsOptional()
  @Matches(REGEX_DINHEIRO, { message: 'saldoInicial inválido.' })
  saldoInicial?: string;

  /** Data do saldo inicial (padrão: hoje). */
  @IsOptional()
  @Matches(REGEX_DATA, { message: 'dataSaldoInicial deve ser YYYY-MM-DD.' })
  dataSaldoInicial?: string;
}

export class AtualizarContaDto extends PartialType(
  OmitType(CriarContaDto, ['id', 'saldoInicial', 'dataSaldoInicial'] as const),
) {
  @IsOptional()
  @IsBoolean()
  arquivada?: boolean;
}
