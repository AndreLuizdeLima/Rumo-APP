import { IntersectionType, PartialType } from '@nestjs/mapped-types';
import { Transform } from 'class-transformer';
import {
  IsEnum,
  IsIn,
  IsNotEmpty,
  IsOptional,
  IsString,
  IsUUID,
  Matches,
  MaxLength,
  ValidateIf,
} from 'class-validator';
import { PaginationQueryDto } from '@/shared/dto/pagination-query.dto';
import { OrigemTransacao, TipoTransacao } from '../financeiro.enums';
import { REGEX_DATA, REGEX_DINHEIRO } from '../financeiro.utils';
import { CriacaoBaseDto } from './criacao-base.dto';

const opcionalNulo = () =>
  ValidateIf((_, valor) => valor !== null && valor !== undefined);

export class CamposTransacaoDto {
  @IsEnum(TipoTransacao)
  tipo!: TipoTransacao;

  @IsString()
  @IsNotEmpty()
  @MaxLength(255)
  descricao!: string;

  /** Sempre positivo; o sentido vem do tipo. */
  @Matches(REGEX_DINHEIRO, { message: 'valor inválido.' })
  valor!: string;

  @Matches(REGEX_DATA, { message: 'data deve ser YYYY-MM-DD.' })
  data!: string;

  @opcionalNulo()
  @IsUUID()
  contaOrigemId?: string | null;

  @opcionalNulo()
  @IsUUID()
  contaDestinoId?: string | null;

  @opcionalNulo()
  @IsUUID()
  categoriaId?: string | null;

  @opcionalNulo()
  @IsString()
  @MaxLength(5000)
  observacao?: string | null;
}

export class CriarTransacaoDto extends IntersectionType(
  CriacaoBaseDto,
  CamposTransacaoDto,
) {
  /** SALDO_INICIAL é gerado só pelo servidor. */
  @IsOptional()
  @IsIn([OrigemTransacao.MANUAL, OrigemTransacao.AJUSTE])
  origem?: OrigemTransacao;
}

export class AtualizarTransacaoDto extends PartialType(CamposTransacaoDto) {}

export class ListarTransacoesDto extends PaginationQueryDto {
  @IsOptional()
  @Matches(REGEX_DATA, { message: 'dataInicial deve ser YYYY-MM-DD.' })
  dataInicial?: string;

  @IsOptional()
  @Matches(REGEX_DATA, { message: 'dataFinal deve ser YYYY-MM-DD.' })
  dataFinal?: string;

  @IsOptional()
  @IsEnum(TipoTransacao)
  tipo?: TipoTransacao;

  @IsOptional()
  @IsUUID()
  contaId?: string;

  /** Inclui as subcategorias. */
  @IsOptional()
  @IsUUID()
  categoriaId?: string;

  @IsOptional()
  @Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? value.trim() : value,
  )
  @IsString()
  @MaxLength(100)
  busca?: string;
}
