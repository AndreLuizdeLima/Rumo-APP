import { Type } from 'class-transformer';
import { IsInt, IsOptional, Max, Min } from 'class-validator';

export class PaginationQueryDto {
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  page = 1;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(100)
  limit = 20;
}

export interface Paginado<T> {
  data: T[];
  meta: { page: number; limit: number; total: number; hasNextPage: boolean };
}

export function paginar<T>(
  data: T[],
  total: number,
  { page, limit }: PaginationQueryDto,
): Paginado<T> {
  return {
    data,
    meta: { page, limit, total, hasNextPage: page * limit < total },
  };
}
