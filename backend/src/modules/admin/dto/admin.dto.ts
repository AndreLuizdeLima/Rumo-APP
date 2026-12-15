import { IsBoolean, IsOptional, IsString, MaxLength } from 'class-validator';
import { PaginationQueryDto } from '@/shared/dto/pagination-query.dto';

export class ListarUsuariosAdminDto extends PaginationQueryDto {
  /** Busca por nome ou e-mail. */
  @IsOptional()
  @IsString()
  @MaxLength(100)
  busca?: string;
}

export class DefinirAtivoDto {
  @IsBoolean()
  isActive!: boolean;
}
