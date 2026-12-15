import { IsNotEmpty, IsString, MaxLength } from 'class-validator';

export class ExcluirContaDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(200)
  senha!: string;
}
