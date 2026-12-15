import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  Patch,
  Post,
  UseGuards,
} from '@nestjs/common';
import { JwtAuthGuard } from '@/core/auth/guards/jwt-auth.guard';
import { UsuarioAtual } from '@/shared/decorators/usuario-atual.decorator';
import { AlterarSenhaDto } from './dto/alterar-senha.dto';
import { ExcluirContaDto } from './dto/excluir-conta.dto';
import { UpdateMeDto } from './dto/update-me.dto';
import { UsersService } from './users.service';

@UseGuards(JwtAuthGuard)
@Controller('usuarios')
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Get('me')
  me(@UsuarioAtual() usuarioId: string) {
    return this.usersService.me(usuarioId);
  }

  @Patch('me')
  atualizar(@UsuarioAtual() usuarioId: string, @Body() dto: UpdateMeDto) {
    return this.usersService.atualizarMe(usuarioId, dto);
  }

  @HttpCode(HttpStatus.NO_CONTENT)
  @Post('me/senha')
  alterarSenha(
    @UsuarioAtual() usuarioId: string,
    @Body() dto: AlterarSenhaDto,
  ) {
    return this.usersService.alterarSenha(usuarioId, dto);
  }

  @HttpCode(HttpStatus.NO_CONTENT)
  @Delete('me')
  excluir(@UsuarioAtual() usuarioId: string, @Body() dto: ExcluirContaDto) {
    return this.usersService.excluirConta(usuarioId, dto.senha);
  }
}
