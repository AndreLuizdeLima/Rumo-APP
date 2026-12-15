import { Module } from '@nestjs/common';
import { OperacoesModule } from '@/modules/financeiro/operacoes/operacoes.module';
import { ResumoController } from './resumo.controller';
import { ResumoService } from './resumo.service';

@Module({
  imports: [OperacoesModule],
  controllers: [ResumoController],
  providers: [ResumoService],
})
export class ResumoModule {}
