import { randomUUID } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import type { EntityManager } from 'typeorm';
import { Categoria } from './entities/categoria.entity';
import { Conta } from './entities/conta.entity';
import { TipoCategoria, TipoConta } from './financeiro.enums';

interface CategoriaPadrao {
  nome: string;
  icone: string;
  cor: string;
}

export const CATEGORIAS_PADRAO: Record<TipoCategoria, CategoriaPadrao[]> = {
  [TipoCategoria.DESPESA]: [
    { nome: 'Alimentação', icone: 'utensils', cor: '#E07A5F' },
    { nome: 'Moradia', icone: 'home', cor: '#8E6C8A' },
    { nome: 'Transporte', icone: 'car', cor: '#3D5A80' },
  ],
  [TipoCategoria.RECEITA]: [
    { nome: 'Salário', icone: 'briefcase', cor: '#2B9348' },
    { nome: 'Freelance', icone: 'edit', cor: '#55A630' },
    { nome: 'Rendimentos', icone: 'trending-up', cor: '#80B918' },
  ],
};

/**
 * Dados iniciais de uma carteira nova. Deve ser chamado dentro de uma
 * transação aberta pelo CarteiraTransacaoService (RLS já configurada).
 */
@Injectable()
export class ImplantacaoCarteiraService {
  async criarDadosIniciais(
    manager: EntityManager,
    carteiraId: string,
    usuarioId: string,
  ): Promise<void> {
    const base = { carteiraId, criadoPorId: usuarioId };
    for (const tipo of [TipoCategoria.DESPESA, TipoCategoria.RECEITA]) {
      for (const [ordem, padrao] of CATEGORIAS_PADRAO[tipo].entries()) {
        const categoria = manager.create(Categoria, {
          ...base,
          id: randomUUID(),
          nome: padrao.nome,
          tipo,
          icone: padrao.icone,
          cor: padrao.cor,
          ordem,
        });
        await manager.insert(Categoria, categoria);
      }
    }
    await manager.insert(Conta, {
      ...base,
      id: randomUUID(),
      nome: 'Dinheiro',
      tipo: TipoConta.DINHEIRO,
      icone: 'dollar-sign',
      cor: '#2A9D8F',
    });
  }
}
