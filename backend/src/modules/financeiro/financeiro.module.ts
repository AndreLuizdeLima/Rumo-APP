import { Module } from '@nestjs/common';
import { CategoriasModule } from './categorias/categorias.module';
import { ContasModule } from './contas/contas.module';
import { ResumoModule } from './resumo/resumo.module';
import { SincronizacaoModule } from './sincronizacao/sincronizacao.module';
import { TransacoesModule } from './transacoes/transacoes.module';

/** Agregador: só importa os submódulos. */
@Module({
  imports: [
    ContasModule,
    CategoriasModule,
    TransacoesModule,
    ResumoModule,
    SincronizacaoModule,
  ],
})
export class FinanceiroModule {}
