import { Controller, Get, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '@/core/auth/guards/jwt-auth.guard';
import { UsuarioAtual } from '@/shared/decorators/usuario-atual.decorator';
import { CarteirasService } from './carteiras.service';

@UseGuards(JwtAuthGuard)
@Controller('carteiras')
export class CarteirasController {
  constructor(private readonly carteiras: CarteirasService) {}

  @Get()
  listar(@UsuarioAtual() usuarioId: string) {
    return this.carteiras.listarDoUsuario(usuarioId);
  }
}
