import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { EntityManager, Repository } from 'typeorm';
import { Carteira } from './entities/carteira.entity';
import {
  MembroCarteira,
  PapelCarteira,
} from './entities/membro-carteira.entity';

export interface CarteiraDoUsuario {
  id: string;
  nome: string;
  moeda: string;
  papel: PapelCarteira;
}

@Injectable()
export class CarteirasService {
  constructor(
    @InjectRepository(MembroCarteira)
    private readonly membros: Repository<MembroCarteira>,
  ) {}

  async listarDoUsuario(usuarioId: string): Promise<CarteiraDoUsuario[]> {
    return this.membros
      .createQueryBuilder('m')
      .innerJoin(Carteira, 'c', 'c.id = m.carteiraId')
      .select(['c.id AS id', 'c.nome AS nome', 'c.moeda AS moeda'])
      .addSelect('m.papel', 'papel')
      .where('m.usuarioId = :usuarioId', { usuarioId })
      .orderBy('m.criadoEm', 'ASC')
      .getRawMany<CarteiraDoUsuario>();
  }

  /** Papel do usuário na carteira, ou null se ele não é membro. */
  async papelNaCarteira(
    usuarioId: string,
    carteiraId: string,
  ): Promise<PapelCarteira | null> {
    const membro = await this.membros.findOneBy({ usuarioId, carteiraId });
    return membro?.papel ?? null;
  }

  async carteirasComoDono(usuarioId: string): Promise<string[]> {
    const membros = await this.membros.findBy({
      usuarioId,
      papel: PapelCarteira.DONO,
    });
    return membros.map((m) => m.carteiraId);
  }

  async criar(
    manager: EntityManager,
    dados: { id: string; nome: string; donoId: string },
  ): Promise<Carteira> {
    const carteira = await manager.save(
      manager.create(Carteira, { id: dados.id, nome: dados.nome }),
    );
    await manager.save(
      manager.create(MembroCarteira, {
        carteiraId: carteira.id,
        usuarioId: dados.donoId,
        papel: PapelCarteira.DONO,
      }),
    );
    return carteira;
  }

  /**
   * Exclui as carteiras em que o usuário é o único membro. Os dados financeiros
   * saem por ON DELETE CASCADE a partir de `carteira`.
   */
  async excluirCarteirasExclusivas(
    manager: EntityManager,
    usuarioId: string,
  ): Promise<number> {
    const ids = await manager
      .createQueryBuilder(MembroCarteira, 'm')
      .select('m.carteiraId', 'carteiraId')
      .where(
        'm.carteiraId IN ' +
          manager
            .createQueryBuilder(MembroCarteira, 'u')
            .subQuery()
            .select('u.carteiraId')
            .from(MembroCarteira, 'u')
            .where('u.usuarioId = :usuarioId')
            .getQuery(),
      )
      .setParameter('usuarioId', usuarioId)
      .groupBy('m.carteiraId')
      .having('COUNT(*) = 1')
      .getRawMany<{ carteiraId: string }>();
    if (!ids.length) return 0;
    await manager.delete(
      Carteira,
      ids.map((i) => i.carteiraId),
    );
    return ids.length;
  }
}
