import { randomUUID } from 'node:crypto';
import { Injectable, NotFoundException } from '@nestjs/common';
import type { EntityManager } from 'typeorm';
import { CarteiraContexto } from '@/core/carteiras/carteira-contexto';
import { CarteiraTransacaoService } from '@/core/carteiras/carteira-transacao.service';
import { paginar, Paginado } from '@/shared/dto/pagination-query.dto';
import {
  AtualizarTransacaoDto,
  CriarTransacaoDto,
  ListarTransacoesDto,
} from './dto/transacao.dto';
import { Categoria } from './entities/categoria.entity';
import { Transacao } from './entities/transacao.entity';
import { OrigemTransacao } from './financeiro.enums';
import { dinheiro, hoje } from './financeiro.utils';
import { FinanceiroValidacoesService } from './financeiro-validacoes.service';
import {
  alteradoDepois,
  conflitoDeEdicao,
  criarIdempotente,
  ResultadoCriacao,
  traduzirConflito,
} from './idempotencia';
import {
  tipoCategoriaEsperado,
  validarEstruturaTransacao,
} from './transacao.regras';

type ConteudoTransacao = Pick<
  Transacao,
  | 'tipo'
  | 'origem'
  | 'descricao'
  | 'valor'
  | 'data'
  | 'contaOrigemId'
  | 'contaDestinoId'
  | 'categoriaId'
  | 'observacao'
>;

@Injectable()
export class TransacoesService {
  constructor(
    private readonly carteira: CarteiraTransacaoService,
    private readonly contexto: CarteiraContexto,
    private readonly validacoes: FinanceiroValidacoesService,
  ) {}

  listar(filtro: ListarTransacoesDto): Promise<Paginado<Transacao>> {
    return this.carteira.executar(async (m) => {
      const q = m.createQueryBuilder(Transacao, 't');
      if (filtro.dataInicial)
        q.andWhere('t.data >= :dataInicial', {
          dataInicial: filtro.dataInicial,
        });
      if (filtro.dataFinal)
        q.andWhere('t.data <= :dataFinal', { dataFinal: filtro.dataFinal });
      if (filtro.tipo) q.andWhere('t.tipo = :tipo', { tipo: filtro.tipo });
      if (filtro.contaId)
        q.andWhere('(t.contaOrigemId = :conta OR t.contaDestinoId = :conta)', {
          conta: filtro.contaId,
        });
      if (filtro.categoriaId)
        q.andWhere(
          't.categoriaId IN ' +
            q
              .subQuery()
              .select('c.id')
              .from(Categoria, 'c')
              .where('(c.id = :categoria OR c.categoriaPaiId = :categoria)')
              .getQuery(),
          { categoria: filtro.categoriaId },
        );
      if (filtro.busca)
        q.andWhere("t.descricao ILIKE :busca ESCAPE '\\'", {
          busca: `%${filtro.busca.replace(/[\\%_]/g, (c) => `\\${c}`)}%`,
        });
      const [data, total] = await q
        .orderBy('t.data', 'DESC')
        .addOrderBy('t.criadoEm', 'DESC')
        .addOrderBy('t.id', 'DESC')
        .skip((filtro.page - 1) * filtro.limit)
        .take(filtro.limit)
        .getManyAndCount();
      return paginar(data, total, filtro);
    });
  }

  buscar(id: string): Promise<Transacao> {
    return this.carteira.executar((m) => this.obter(m, id));
  }

  /** Idempotente pelo id (seção 8). */
  criar(dto: CriarTransacaoDto): Promise<ResultadoCriacao<Transacao>> {
    const conteudo: ConteudoTransacao = {
      tipo: dto.tipo,
      origem: dto.origem ?? OrigemTransacao.MANUAL,
      descricao: dto.descricao.trim(),
      valor: dinheiro(dto.valor),
      data: dto.data,
      contaOrigemId: dto.contaOrigemId ?? null,
      contaDestinoId: dto.contaDestinoId ?? null,
      categoriaId: dto.categoriaId ?? null,
      observacao: dto.observacao ?? null,
    };
    return traduzirConflito(() =>
      this.carteira.executar((m) =>
        criarIdempotente(m, Transacao, dto.id, conteudo, async () => {
          await this.validar(m, conteudo);
          const id = dto.id ?? randomUUID();
          await m.insert(Transacao, {
            ...conteudo,
            id,
            carteiraId: this.contexto.carteiraId!,
            criadoPorId: this.contexto.usuarioId ?? null,
          });
          return m.findOneByOrFail(Transacao, { id });
        }),
      ),
    );
  }

  /**
   * Diferente do Fluxo, transações são editáveis. Só as referências alteradas
   * são revalidadas, para permitir editar a descrição de uma transação antiga
   * cuja conta já foi arquivada.
   */
  atualizar(
    id: string,
    dto: AtualizarTransacaoDto,
    ifUnmodifiedSince?: string,
  ): Promise<Transacao> {
    return this.carteira.executar(async (m) => {
      const atual = await this.obter(m, id, true);
      if (alteradoDepois(atual.atualizadoEm, ifUnmodifiedSince))
        throw conflitoDeEdicao(atual);

      const novo: ConteudoTransacao = {
        tipo: dto.tipo ?? atual.tipo,
        origem: atual.origem,
        descricao: dto.descricao?.trim() ?? atual.descricao,
        valor: dto.valor !== undefined ? dinheiro(dto.valor) : atual.valor,
        data: dto.data ?? atual.data,
        contaOrigemId:
          dto.contaOrigemId !== undefined
            ? dto.contaOrigemId
            : atual.contaOrigemId,
        contaDestinoId:
          dto.contaDestinoId !== undefined
            ? dto.contaDestinoId
            : atual.contaDestinoId,
        categoriaId:
          dto.categoriaId !== undefined ? dto.categoriaId : atual.categoriaId,
        observacao:
          dto.observacao !== undefined ? dto.observacao : atual.observacao,
      };
      await this.validar(m, novo, atual);
      await m.update(Transacao, id, novo);
      return this.obter(m, id);
    });
  }

  excluir(id: string): Promise<void> {
    return this.carteira.executar(async (m) => {
      await this.obter(m, id, true);
      await m.softDelete(Transacao, id);
    });
  }

  private async validar(
    m: EntityManager,
    t: ConteudoTransacao,
    anterior?: ConteudoTransacao,
  ): Promise<void> {
    validarEstruturaTransacao(t, hoje());
    const mudou = (campo: keyof ConteudoTransacao) =>
      !anterior || anterior[campo] !== t[campo];

    for (const campo of ['contaOrigemId', 'contaDestinoId'] as const) {
      const contaId = t[campo];
      if (contaId && mudou(campo)) await this.validacoes.contaAtiva(m, contaId);
    }
    if (t.categoriaId && (mudou('categoriaId') || mudou('tipo')))
      await this.validacoes.categoriaAtiva(
        m,
        t.categoriaId,
        tipoCategoriaEsperado(t.tipo),
      );
  }

  private async obter(m: EntityManager, id: string, lock = false) {
    const transacao = await m.findOne(Transacao, {
      where: { id },
      ...(lock ? { lock: { mode: 'pessimistic_write' as const } } : {}),
    });
    if (!transacao) throw new NotFoundException('Transação não encontrada.');
    return transacao;
  }
}
