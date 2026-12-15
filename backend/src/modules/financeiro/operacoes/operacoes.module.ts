import { Module } from '@nestjs/common';
import { CategoriasService } from './categorias.service';
import { ContasService } from './contas.service';
import { FinanceiroValidacoesService } from './financeiro-validacoes.service';
import { ImplantacaoCarteiraService } from './implantacao-carteira.service';
import { SaldosService } from './saldos.service';
import { TransacoesService } from './transacoes.service';

/**
 * Módulo interno com os serviços financeiros compartilhados. Nenhum serviço
 * usa @InjectRepository: todo acesso passa pelo CarteiraTransacaoService (RLS).
 */
@Module({
  providers: [
    FinanceiroValidacoesService,
    ContasService,
    CategoriasService,
    TransacoesService,
    SaldosService,
    ImplantacaoCarteiraService,
  ],
  exports: [
    ContasService,
    CategoriasService,
    TransacoesService,
    SaldosService,
    ImplantacaoCarteiraService,
  ],
})
export class OperacoesModule {}
