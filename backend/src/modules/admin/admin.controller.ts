import {
  Body,
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Query,
  UseGuards,
} from '@nestjs/common';
import { JwtAuthGuard } from '@/core/auth/guards/jwt-auth.guard';
import { RolesGuard } from '@/core/auth/guards/roles.guard';
import { Roles } from '@/shared/decorators/roles.decorator';
import { UsuarioAtual } from '@/shared/decorators/usuario-atual.decorator';
import { AdminService } from './admin.service';
import { DefinirAtivoDto, ListarUsuariosAdminDto } from './dto/admin.dto';

@UseGuards(JwtAuthGuard, RolesGuard)
@Roles('ADMIN')
@Controller('admin')
export class AdminController {
  constructor(private readonly admin: AdminService) {}

  @Get('usuarios')
  listarUsuarios(@Query() filtro: ListarUsuariosAdminDto) {
    return this.admin.listarUsuarios(filtro);
  }

  @Patch('usuarios/:id/ativo')
  definirAtivo(
    @UsuarioAtual() adminId: string,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: DefinirAtivoDto,
  ) {
    return this.admin.definirAtivo(adminId, id, dto.isActive);
  }

  @Get('metricas')
  metricas() {
    return this.admin.metricas();
  }
}
