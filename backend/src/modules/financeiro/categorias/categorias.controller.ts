import {
  Body,
  Delete,
  Get,
  Headers,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Res,
} from '@nestjs/common';
import type { Response } from 'express';
import { CategoriasService } from '@/modules/financeiro/operacoes/categorias.service';
import {
  AtualizarCategoriaDto,
  CriarCategoriaDto,
} from '@/modules/financeiro/operacoes/dto/categoria.dto';
import { FinanceiroController } from '@/shared/decorators/financeiro-controller.decorator';
import { responderCriacao } from '@/shared/http';

@FinanceiroController('categorias')
export class CategoriasController {
  constructor(private readonly categorias: CategoriasService) {}

  @Get()
  listar() {
    return this.categorias.listar();
  }

  @Get(':id')
  buscar(@Param('id', ParseUUIDPipe) id: string) {
    return this.categorias.buscar(id);
  }

  @Post()
  async criar(
    @Body() dto: CriarCategoriaDto,
    @Res({ passthrough: true }) res: Response,
  ) {
    return responderCriacao(res, await this.categorias.criar(dto));
  }

  @Patch(':id')
  atualizar(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: AtualizarCategoriaDto,
    @Headers('if-unmodified-since') ifUnmodifiedSince?: string,
  ) {
    return this.categorias.atualizar(id, dto, ifUnmodifiedSince);
  }

  @HttpCode(HttpStatus.NO_CONTENT)
  @Delete(':id')
  excluir(@Param('id', ParseUUIDPipe) id: string) {
    return this.categorias.excluir(id);
  }
}
