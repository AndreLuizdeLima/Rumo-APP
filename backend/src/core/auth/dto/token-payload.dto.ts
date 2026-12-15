import type { PapelUsuario } from '@/core/users/entities/user.entity';

export type TokenType = 'access' | 'refresh';

export class TokenPayLoadDto {
  sub!: string;
  email!: string;
  tokenType!: TokenType;
  papel!: PapelUsuario;
  iat!: number;
  exp!: number;
  aud!: string;
  iss!: string;
}
