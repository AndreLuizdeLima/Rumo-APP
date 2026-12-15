import { Module } from '@nestjs/common';
import { OperacoesModule } from '@/modules/financeiro/operacoes/operacoes.module';
import { ContasController } from './contas.controller';

@Module({
  imports: [OperacoesModule],
  controllers: [ContasController],
})
export class ContasModule {}
