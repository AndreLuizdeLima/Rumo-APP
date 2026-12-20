import { randomUUID } from 'node:crypto';
import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import Big from 'big.js';
import type { EntityManager } from 'typeorm';
import { CarteiraContexto } from '@/core/carteiras/carteira-contexto';
import { CarteiraTransacaoService } from '@/core/carteiras/carteira-transacao.service';
import { AtualizarContaDto, CriarContaDto } from './dto/conta.dto';
import { Conta } from './entities/conta.entity';
import { Transacao } from './entities/transacao.entity';
import { OrigemTransacao, TipoTransacao } from './financeiro.enums';
import { dinheiro, hoje } from './financeiro.utils';
import {
  alteradoDepois,
  conflitoDeEdicao,
  criarIdempotente,
  ResultadoCriacao,
  traduzirConflito,
} from './idempotencia';
import { validarEstruturaTransacao } from './transacao.regras';

@Injectable()
export class ContasService {
  constructor(
    private readonly carteira: CarteiraTransacaoService,
    private readonly contexto: CarteiraContexto,
  ) {}

  listar(): Promise<Conta[]> {
    return this.carteira.executar((m) =>
      m.find(Conta, { order: { arquivada: 'ASC', nome: 'ASC' } }),
    );
  }

  buscar(id: string): Promise<Conta> {
    return this.carteira.executar((m) => this.obter(m, id));
  }

  criar(dto: CriarContaDto): Promise<ResultadoCriacao<Conta>> {
    const conteudo: Partial<Conta> = {
      nome: dto.nome.trim(),
      bancoCodigo: dto.bancoCodigo ?? null,
      bancoNome: dto.bancoNome?.trim() || null,
      tipo: dto.tipo,
      cor: dto.cor ?? null,
      icone: dto.icone ?? null,
      incluirNoSaldoTotal: dto.incluirNoSaldoTotal ?? true,
    };
    return traduzirConflito(() =>
      this.carteira.executar((m) =>
        criarIdempotente(m, Conta, dto.id, conteudo, async () => {
          const conta = await this.inserir(m, { id: dto.id, ...conteudo });
          const saldoInicial = dinheiro(dto.saldoInicial ?? '0');
          if (new Big(saldoInicial).gt(0))
            await this.criarSaldoInicial(
              m,
              conta.id,
              saldoInicial,
              dto.dataSaldoInicial ?? hoje(),
            );
          return conta;
        }),
      ),
    );
  }

  /** Usado também pela implantação da carteira no cadastro. */
  async inserir(manager: EntityManager, dados: Partial<Conta>): Promise<Conta> {
    const id = dados.id ?? randomUUID();
    await manager.insert(Conta, {
      ...dados,
      id,
      carteiraId: this.carteiraDaTransacao(),
      criadoPorId: dados.criadoPorId ?? this.contexto.usuarioId ?? null,
    });
    return manager.findOneByOrFail(Conta, { id });
  }

  atualizar(
    id: string,
    dto: AtualizarContaDto,
    ifUnmodifiedSince?: string,
  ): Promise<Conta> {
    return this.carteira.executar(async (m) => {
      const conta = await this.obter(m, id, true);
      if (alteradoDepois(conta.atualizadoEm, ifUnmodifiedSince))
        throw conflitoDeEdicao(conta);
      await m.update(Conta, id, {
        ...dto,
        ...(dto.nome !== undefined ? { nome: dto.nome.trim() } : {}),
      });
      return this.obter(m, id);
    });
  }

  /** Conta com transações só pode ser arquivada. */
  excluir(id: string): Promise<void> {
    return this.carteira.executar(async (m) => {
      await this.obter(m, id, true);
      const emUso = await m
        .createQueryBuilder(Transacao, 't')
        .where('(t.contaOrigemId = :id OR t.contaDestinoId = :id)', { id })
        .getExists();
      if (emUso)
        throw new ConflictException(
          'Conta com transações só pode ser arquivada.',
        );
      await m.softDelete(Conta, id);
    });
  }

  private async criarSaldoInicial(
    m: EntityManager,
    contaId: string,
    valor: string,
    data: string,
  ) {
    const transacao = {
      tipo: TipoTransacao.ENTRADA,
      origem: OrigemTransacao.SALDO_INICIAL,
      data,
      contaOrigemId: null,
      contaDestinoId: contaId,
      categoriaId: null,
    };
    validarEstruturaTransacao(transacao, hoje());
    await m.insert(Transacao, {
      ...transacao,
      id: randomUUID(),
      descricao: 'Saldo inicial',
      valor,
      carteiraId: this.carteiraDaTransacao(),
      criadoPorId: this.contexto.usuarioId ?? null,
    });
  }

  private async obter(m: EntityManager, id: string, lock = false) {
    const conta = await m.findOne(Conta, {
      where: { id },
      ...(lock ? { lock: { mode: 'pessimistic_write' as const } } : {}),
    });
    if (!conta) throw new NotFoundException('Conta não encontrada.');
    return conta;
  }

  private carteiraDaTransacao(): string {
    return this.contexto.carteiraId!;
  }
}
