import { IsOptional, IsUUID } from 'class-validator';

/** O cliente pode enviar o id (criação offline). Nunca há carteiraId no corpo. */
export class CriacaoBaseDto {
  @IsOptional()
  @IsUUID()
  id?: string;
}
