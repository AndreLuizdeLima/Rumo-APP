import { Get, Query } from '@nestjs/common';
import { FinanceiroController } from '@/shared/decorators/financeiro-controller.decorator';
import { ResumoQueryDto } from './dto/resumo-query.dto';
import { ResumoService } from './resumo.service';

@FinanceiroController('resumo')
export class ResumoController {
  constructor(private readonly resumoService: ResumoService) {}

  @Get()
  resumo(@Query() query: ResumoQueryDto) {
    return this.resumoService.resumo(query.competencia);
  }
}
