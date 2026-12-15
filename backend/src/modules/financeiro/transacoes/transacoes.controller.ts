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
  Query,
  Res,
} from '@nestjs/common';
import type { Response } from 'express';
import { TransacoesService } from '@/modules/financeiro/operacoes/transacoes.service';
import {
  AtualizarTransacaoDto,
  CriarTransacaoDto,
  ListarTransacoesDto,
} from '@/modules/financeiro/operacoes/dto/transacao.dto';
import { FinanceiroController } from '@/shared/decorators/financeiro-controller.decorator';
import { responderCriacao } from '@/shared/http';

@FinanceiroController('transacoes')
export class TransacoesController {
  constructor(private readonly transacoes: TransacoesService) {}

  @Get()
  listar(@Query() filtro: ListarTransacoesDto) {
    return this.transacoes.listar(filtro);
  }

  @Get(':id')
  buscar(@Param('id', ParseUUIDPipe) id: string) {
    return this.transacoes.buscar(id);
  }

  @Post()
  async criar(
    @Body() dto: CriarTransacaoDto,
    @Res({ passthrough: true }) res: Response,
  ) {
    return responderCriacao(res, await this.transacoes.criar(dto));
  }

  @Patch(':id')
  atualizar(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: AtualizarTransacaoDto,
    @Headers('if-unmodified-since') ifUnmodifiedSince?: string,
  ) {
    return this.transacoes.atualizar(id, dto, ifUnmodifiedSince);
  }

  @HttpCode(HttpStatus.NO_CONTENT)
  @Delete(':id')
  excluir(@Param('id', ParseUUIDPipe) id: string) {
    return this.transacoes.excluir(id);
  }
}
