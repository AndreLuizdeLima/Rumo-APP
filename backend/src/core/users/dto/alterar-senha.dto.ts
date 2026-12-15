import { IsNotEmpty, IsString, MaxLength, MinLength } from 'class-validator';

export class AlterarSenhaDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(200)
  senhaAtual!: string;

  @IsString()
  @MinLength(8)
  @MaxLength(200)
  novaSenha!: string;
}
