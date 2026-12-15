import { Get, Query } from '@nestjs/common';
import { FinanceiroController } from '@/shared/decorators/financeiro-controller.decorator';
import { SincronizacaoQueryDto } from './dto/sincronizacao-query.dto';
import { SincronizacaoService } from './sincronizacao.service';

@FinanceiroController('sincronizacao')
export class SincronizacaoController {
  constructor(private readonly sincronizacao: SincronizacaoService) {}

  @Get()
  sincronizar(@Query() query: SincronizacaoQueryDto) {
    return this.sincronizacao.sincronizar(query.desde);
  }
}
