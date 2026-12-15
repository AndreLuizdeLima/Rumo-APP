import { OmitType, PartialType } from '@nestjs/mapped-types';
import {
  IsBoolean,
  IsEnum,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  IsUUID,
  Matches,
  MaxLength,
  Min,
  ValidateIf,
} from 'class-validator';
import { TipoCategoria } from '../financeiro.enums';
import { REGEX_COR } from '../financeiro.utils';
import { CriacaoBaseDto } from './criacao-base.dto';

export class CriarCategoriaDto extends CriacaoBaseDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(60)
  nome!: string;

  @IsEnum(TipoCategoria)
  tipo!: TipoCategoria;

  @IsOptional()
  @Matches(REGEX_COR, { message: 'cor deve ser hexadecimal (#RRGGBB).' })
  cor?: string;

  @IsOptional()
  @IsString()
  @MaxLength(50)
  icone?: string;

  @IsOptional()
  @IsUUID()
  categoriaPaiId?: string;

  @IsOptional()
  @IsInt()
  @Min(0)
  ordem?: number;
}

/** O tipo não muda depois de criada. `categoriaPaiId: null` torna a categoria raiz. */
export class AtualizarCategoriaDto extends PartialType(
  OmitType(CriarCategoriaDto, ['id', 'tipo', 'categoriaPaiId'] as const),
) {
  @IsOptional()
  @ValidateIf((_, valor) => valor !== null)
  @IsUUID()
  categoriaPaiId?: string | null;

  @IsOptional()
  @IsBoolean()
  arquivada?: boolean;
}
