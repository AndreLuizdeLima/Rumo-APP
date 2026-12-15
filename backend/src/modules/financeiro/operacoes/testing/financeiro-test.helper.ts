import { jest } from '@jest/globals';
import type { EntityManager } from 'typeorm';
import type { CarteiraContexto } from '@/core/carteiras/carteira-contexto';
import type { CarteiraTransacaoService } from '@/core/carteiras/carteira-transacao.service';
import { Transacao } from '../entities/transacao.entity';
import { OrigemTransacao, TipoTransacao } from '../financeiro.enums';

export const CARTEIRA_ID = '11111111-1111-4111-8111-111111111111';
export const USUARIO_ID = '22222222-2222-4222-8222-222222222222';
export const CONTA_ID = '33333333-3333-4333-8333-333333333333';
export const CONTA_2_ID = '44444444-4444-4444-8444-444444444444';
export const CATEGORIA_ID = '55555555-5555-4555-8555-555555555555';
export const TRANSACAO_ID = '66666666-6666-4666-8666-666666666666';

type Fn = (...args: any[]) => any;

/** EntityManager simulado: cada método é um jest.fn configurável no teste. */
export function criarManagerSimulado() {
  const qb: Record<string, jest.Mock<Fn>> = {};
  for (const metodo of [
    'where',
    'andWhere',
    'select',
    'addSelect',
    'groupBy',
    'addGroupBy',
    'orderBy',
    'addOrderBy',
    'skip',
    'take',
    'setLock',
  ])
    qb[metodo] = jest.fn<Fn>(() => qb);
  qb.getExists = jest.fn<Fn>(() => Promise.resolve(false));
  qb.getRawMany = jest.fn<Fn>(() => Promise.resolve([]));
  qb.getManyAndCount = jest.fn<Fn>(() => Promise.resolve([[], 0]));

  const manager = {
    findOne: jest.fn<Fn>(() => Promise.resolve(null)),
    findOneByOrFail: jest.fn<Fn>(),
    find: jest.fn<Fn>(() => Promise.resolve([])),
    existsBy: jest.fn<Fn>(() => Promise.resolve(false)),
    insert: jest.fn<Fn>(() => Promise.resolve({})),
    update: jest.fn<Fn>(() => Promise.resolve({ affected: 1 })),
    softDelete: jest.fn<Fn>(() => Promise.resolve({ affected: 1 })),
    query: jest.fn<Fn>(() => Promise.resolve([])),
    createQueryBuilder: jest.fn<Fn>(() => qb),
  };
  return { manager, qb, em: manager as unknown as EntityManager };
}

/** CarteiraTransacaoService simulado: executa a função com o manager falso. */
export function criarCarteiraSimulada(em: EntityManager) {
  const executar = jest.fn((fn: (m: EntityManager) => Promise<unknown>) =>
    fn(em),
  );
  return {
    executar,
    carteira: { executar } as unknown as CarteiraTransacaoService,
    contexto: {
      carteiraId: CARTEIRA_ID,
      usuarioId: USUARIO_ID,
    } as unknown as CarteiraContexto,
  };
}

export const criarTransacao = (dados: Partial<Transacao> = {}): Transacao =>
  Object.assign(new Transacao(), {
    id: TRANSACAO_ID,
    carteiraId: CARTEIRA_ID,
    criadoPorId: USUARIO_ID,
    tipo: TipoTransacao.SAIDA,
    origem: OrigemTransacao.MANUAL,
    descricao: 'Mercado',
    valor: '50.00',
    data: '2026-12-01',
    contaOrigemId: CONTA_ID,
    contaDestinoId: null,
    categoriaId: CATEGORIA_ID,
    observacao: null,
    criadoEm: new Date('2026-12-01T12:00:00.000Z'),
    atualizadoEm: new Date('2026-12-01T12:00:00.000Z'),
    excluidoEm: null,
    ...dados,
  });

/** Fixa "agora" em 2026-12-14 12:00 em São Paulo. */
export function fixarHoje() {
  jest.useFakeTimers({
    now: new Date('2026-12-14T15:00:00.000Z'),
    doNotFake: ['nextTick', 'setImmediate'],
  });
}
