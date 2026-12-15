import { Module } from '@nestjs/common';
import { OperacoesModule } from '@/modules/financeiro/operacoes/operacoes.module';
import { TransacoesController } from './transacoes.controller';

@Module({
  imports: [OperacoesModule],
  controllers: [TransacoesController],
})
export class TransacoesModule {}
