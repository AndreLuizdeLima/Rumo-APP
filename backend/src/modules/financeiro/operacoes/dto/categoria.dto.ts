import { OmitType, PartialType } from '@nestjs/mapped-types';
import {
  IsBoolean,
  IsEnum,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  Equals,
  ValidateIf,
  Matches,
  MaxLength,
  Min,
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

  @ValidateIf((obj: object) =>
    Object.prototype.hasOwnProperty.call(obj, 'categoriaPaiId'),
  )
  @Equals(undefined, { message: 'Tipos não aceitam subtipos.' })
  categoriaPaiId?: never;

  @IsOptional()
  @IsInt()
  @Min(0)
  ordem?: number;
}

/** O sentido não muda e novos subtipos não são permitidos. */
export class AtualizarCategoriaDto extends PartialType(
  OmitType(CriarCategoriaDto, ['id', 'tipo', 'categoriaPaiId'] as const),
) {
  @ValidateIf((obj: object) =>
    Object.prototype.hasOwnProperty.call(obj, 'categoriaPaiId'),
  )
  @Equals(undefined, { message: 'Tipos não aceitam subtipos.' })
  categoriaPaiId?: never;

  @IsOptional()
  @IsBoolean()
  arquivada?: boolean;
}
