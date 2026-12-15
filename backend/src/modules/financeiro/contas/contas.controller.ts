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
import { ContasService } from '@/modules/financeiro/operacoes/contas.service';
import {
  AtualizarContaDto,
  CriarContaDto,
} from '@/modules/financeiro/operacoes/dto/conta.dto';
import { SaldosQueryDto } from '@/modules/financeiro/operacoes/dto/saldos-query.dto';
import { SaldosService } from '@/modules/financeiro/operacoes/saldos.service';
import { FinanceiroController } from '@/shared/decorators/financeiro-controller.decorator';
import { responderCriacao } from '@/shared/http';

@FinanceiroController('contas')
export class ContasController {
  constructor(
    private readonly contas: ContasService,
    private readonly saldos: SaldosService,
  ) {}

  @Get()
  listar() {
    return this.contas.listar();
  }

  @Get('saldos')
  listarSaldos(@Query() query: SaldosQueryDto) {
    return this.saldos.saldos(query.ate);
  }

  @Get(':id')
  buscar(@Param('id', ParseUUIDPipe) id: string) {
    return this.contas.buscar(id);
  }

  @Post()
  async criar(
    @Body() dto: CriarContaDto,
    @Res({ passthrough: true }) res: Response,
  ) {
    return responderCriacao(res, await this.contas.criar(dto));
  }

  @Patch(':id')
  atualizar(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: AtualizarContaDto,
    @Headers('if-unmodified-since') ifUnmodifiedSince?: string,
  ) {
    return this.contas.atualizar(id, dto, ifUnmodifiedSince);
  }

  @HttpCode(HttpStatus.NO_CONTENT)
  @Delete(':id')
  excluir(@Param('id', ParseUUIDPipe) id: string) {
    return this.contas.excluir(id);
  }
}
