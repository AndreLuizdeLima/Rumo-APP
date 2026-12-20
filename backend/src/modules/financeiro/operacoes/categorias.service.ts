import { randomUUID } from 'node:crypto';
import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import type { EntityManager } from 'typeorm';
import { CarteiraContexto } from '@/core/carteiras/carteira-contexto';
import { CarteiraTransacaoService } from '@/core/carteiras/carteira-transacao.service';
import { AtualizarCategoriaDto, CriarCategoriaDto } from './dto/categoria.dto';
import { Categoria } from './entities/categoria.entity';
import { Transacao } from './entities/transacao.entity';
import {
  alteradoDepois,
  conflitoDeEdicao,
  criarIdempotente,
  ResultadoCriacao,
  traduzirConflito,
} from './idempotencia';

@Injectable()
export class CategoriasService {
  constructor(
    private readonly carteira: CarteiraTransacaoService,
    private readonly contexto: CarteiraContexto,
  ) {}

  listar(): Promise<Categoria[]> {
    return this.carteira.executar((m) =>
      m.find(Categoria, { order: { tipo: 'ASC', ordem: 'ASC', nome: 'ASC' } }),
    );
  }

  buscar(id: string): Promise<Categoria> {
    return this.carteira.executar((m) => this.obter(m, id));
  }

  criar(dto: CriarCategoriaDto): Promise<ResultadoCriacao<Categoria>> {
    const conteudo: Partial<Categoria> = {
      nome: dto.nome.trim(),
      tipo: dto.tipo,
      cor: dto.cor ?? null,
      icone: dto.icone ?? null,
      categoriaPaiId: null,
      ordem: dto.ordem ?? 0,
    };
    return traduzirConflito(() =>
      this.carteira.executar((m) =>
        criarIdempotente(m, Categoria, dto.id, conteudo, async () => {
          return this.inserir(m, { id: dto.id, ...conteudo });
        }),
      ),
    );
  }

  /** Usado também pela implantação da carteira no cadastro. */
  async inserir(
    manager: EntityManager,
    dados: Partial<Categoria>,
  ): Promise<Categoria> {
    const id = dados.id ?? randomUUID();
    await manager.insert(Categoria, {
      ...dados,
      id,
      carteiraId: this.contexto.carteiraId!,
      criadoPorId: dados.criadoPorId ?? this.contexto.usuarioId ?? null,
    });
    return manager.findOneByOrFail(Categoria, { id });
  }

  atualizar(
    id: string,
    dto: AtualizarCategoriaDto,
    ifUnmodifiedSince?: string,
  ): Promise<Categoria> {
    return this.carteira.executar(async (m) => {
      const categoria = await this.obter(m, id, true);
      if (alteradoDepois(categoria.atualizadoEm, ifUnmodifiedSince))
        throw conflitoDeEdicao(categoria);
      await m.update(Categoria, id, {
        ...dto,
        ...(dto.nome !== undefined ? { nome: dto.nome.trim() } : {}),
      });
      return this.obter(m, id);
    });
  }

  /** Categoria com transações só pode ser arquivada. */
  excluir(id: string): Promise<void> {
    return this.carteira.executar(async (m) => {
      await this.obter(m, id, true);
      if (await m.existsBy(Transacao, { categoriaId: id }))
        throw new ConflictException(
          'Categoria com transações só pode ser arquivada.',
        );
      if (await m.existsBy(Categoria, { categoriaPaiId: id }))
        throw new ConflictException(
          'Exclua ou mova as subcategorias antes de excluir a categoria.',
        );
      await m.softDelete(Categoria, id);
    });
  }

  private async obter(m: EntityManager, id: string, lock = false) {
    const categoria = await m.findOne(Categoria, {
      where: { id },
      ...(lock ? { lock: { mode: 'pessimistic_write' as const } } : {}),
    });
    if (!categoria) throw new NotFoundException('Categoria não encontrada.');
    return categoria;
  }
}
