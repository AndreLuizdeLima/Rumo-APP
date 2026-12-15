import { Module } from '@nestjs/common';
import { OperacoesModule } from '@/modules/financeiro/operacoes/operacoes.module';
import { CategoriasController } from './categorias.controller';

@Module({
  imports: [OperacoesModule],
  controllers: [CategoriasController],
})
export class CategoriasModule {}
