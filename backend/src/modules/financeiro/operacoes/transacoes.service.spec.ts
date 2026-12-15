import {
  afterEach,
  beforeEach,
  describe,
  expect,
  it,
  jest,
} from '@jest/globals';
import { ConflictException } from '@nestjs/common';
import { QueryFailedError } from 'typeorm';
import { Categoria } from './entities/categoria.entity';
import { Conta } from './entities/conta.entity';
import { TipoCategoria, TipoConta, TipoTransacao } from './financeiro.enums';
import { FinanceiroValidacoesService } from './financeiro-validacoes.service';
import {
  CATEGORIA_ID,
  CONTA_2_ID,
  CONTA_ID,
  criarCarteiraSimulada,
  criarManagerSimulado,
  criarTransacao,
  fixarHoje,
  TRANSACAO_ID,
} from './testing/financeiro-test.helper';
import { TransacoesService } from './transacoes.service';

const conta = (dados: Partial<Conta> = {}) =>
  Object.assign(new Conta(), {
    id: CONTA_ID,
    tipo: TipoConta.CORRENTE,
    arquivada: false,
    ...dados,
  });
const categoria = (dados: Partial<Categoria> = {}) =>
  Object.assign(new Categoria(), {
    id: CATEGORIA_ID,
    tipo: TipoCategoria.DESPESA,
    arquivada: false,
    ...dados,
  });

function setup() {
  const { manager, em } = criarManagerSimulado();
  const { carteira, contexto } = criarCarteiraSimulada(em);
  const service = new TransacoesService(
    carteira,
    contexto,
    new FinanceiroValidacoesService(),
  );
  // Por padrão, nenhuma transação existe com o id; conta e categoria válidas.
  manager.findOne.mockImplementation((entidade: unknown) => {
    if (entidade === Conta) return Promise.resolve(conta());
    if (entidade === Categoria) return Promise.resolve(categoria());
    return Promise.resolve(null);
  });
  manager.findOneByOrFail.mockImplementation(() =>
    Promise.resolve(criarTransacao()),
  );
  return { service, manager };
}

const dto = {
  id: TRANSACAO_ID,
  tipo: TipoTransacao.SAIDA,
  descricao: ' Mercado ',
  valor: '50',
  data: '2026-12-01',
  contaOrigemId: CONTA_ID,
  categoriaId: CATEGORIA_ID,
};

describe('TransacoesService', () => {
  beforeEach(fixarHoje);
  afterEach(() => jest.useRealTimers());

  describe('criar', () => {
    it('valida, normaliza e insere com carteira e autor do contexto', async () => {
      const { service, manager } = setup();
      const r = await service.criar(dto);
      expect(r.criado).toBe(true);
      expect(manager.insert).toHaveBeenCalledWith(
        expect.anything(),
        expect.objectContaining({
          id: TRANSACAO_ID,
          descricao: 'Mercado',
          valor: '50.00',
          origem: 'MANUAL',
          carteiraId: expect.any(String),
          criadoPorId: expect.any(String),
        }),
      );
    });

    it('rejeita categoria de tipo incompatível', async () => {
      const { service, manager } = setup();
      manager.findOne.mockImplementation((e: unknown) =>
        Promise.resolve(
          e === Categoria
            ? categoria({ tipo: TipoCategoria.RECEITA })
            : e === Conta
              ? conta()
              : null,
        ),
      );
      await expect(service.criar(dto)).rejects.toThrow(
        'Categoria incompatível',
      );
      expect(manager.insert).not.toHaveBeenCalled();
    });

    it('rejeita conta arquivada ou inexistente', async () => {
      const { service, manager } = setup();
      manager.findOne.mockImplementation((e: unknown) =>
        Promise.resolve(
          e === Conta
            ? conta({ arquivada: true })
            : e === Categoria
              ? categoria()
              : null,
        ),
      );
      await expect(service.criar(dto)).rejects.toThrow('Conta arquivada.');
      manager.findOne.mockImplementation((e: unknown) =>
        Promise.resolve(e === Categoria ? categoria() : null),
      );
      await expect(service.criar(dto)).rejects.toThrow('Conta não encontrada.');
    });

    it('rejeita categoria arquivada', async () => {
      const { service, manager } = setup();
      manager.findOne.mockImplementation((e: unknown) =>
        Promise.resolve(
          e === Categoria
            ? categoria({ arquivada: true })
            : e === Conta
              ? conta()
              : null,
        ),
      );
      await expect(service.criar(dto)).rejects.toThrow('Categoria arquivada.');
    });

    it('é idempotente: mesmo id e conteúdo devolve o existente sem inserir', async () => {
      const { service, manager } = setup();
      manager.findOne.mockImplementation((e: unknown) =>
        Promise.resolve(
          e === Conta || e === Categoria ? null : criarTransacao(),
        ),
      );
      const r = await service.criar(dto);
      expect(r).toEqual({ registro: criarTransacao(), criado: false });
      expect(manager.insert).not.toHaveBeenCalled();
    });

    it('mesmo id com conteúdo diferente gera 409', async () => {
      const { service, manager } = setup();
      manager.findOne.mockImplementation(() =>
        Promise.resolve(criarTransacao({ valor: '51.00' })),
      );
      await expect(service.criar(dto)).rejects.toBeInstanceOf(
        ConflictException,
      );
    });

    it('mesmo id de registro excluído gera 409', async () => {
      const { service, manager } = setup();
      manager.findOne.mockImplementation(() =>
        Promise.resolve(criarTransacao({ excluidoEm: new Date() })),
      );
      await expect(service.criar(dto)).rejects.toBeInstanceOf(
        ConflictException,
      );
    });

    it('violação de PK (id de outra carteira, invisível pela RLS) vira 409 genérico', async () => {
      const { service, manager } = setup();
      manager.insert.mockImplementation(() =>
        Promise.reject(
          new QueryFailedError(
            'INSERT',
            [],
            Object.assign(new Error('dup'), { code: '23505' }),
          ),
        ),
      );
      await expect(service.criar(dto)).rejects.toThrow(
        'Já existe um registro com este id.',
      );
    });
  });

  describe('atualizar', () => {
    it('com If-Unmodified-Since antigo retorna 409 com o estado atual', async () => {
      const { service, manager } = setup();
      const atual = criarTransacao({
        atualizadoEm: new Date('2026-12-10T10:00:00.500Z'),
      });
      manager.findOne.mockImplementation(() => Promise.resolve(atual));
      const erro = await service
        .atualizar(TRANSACAO_ID, { descricao: 'x' }, '2026-12-10T10:00:00.000Z')
        .catch((e: unknown) => e);
      expect(erro).toBeInstanceOf(ConflictException);
      expect((erro as ConflictException).getResponse()).toMatchObject({
        atual,
      });
      expect(manager.update).not.toHaveBeenCalled();
    });

    it('com If-Unmodified-Since igual ao atualizadoEm aplica a edição', async () => {
      const { service, manager } = setup();
      const atual = criarTransacao();
      manager.findOne.mockImplementation((e: unknown) =>
        Promise.resolve(
          e === Conta ? conta() : e === Categoria ? categoria() : atual,
        ),
      );
      await service.atualizar(
        TRANSACAO_ID,
        { descricao: 'Feira' },
        atual.atualizadoEm.toISOString(),
      );
      expect(manager.update).toHaveBeenCalledWith(
        expect.anything(),
        TRANSACAO_ID,
        expect.objectContaining({ descricao: 'Feira' }),
      );
    });

    it('revalida a estrutura ao trocar o tipo', async () => {
      const { service, manager } = setup();
      manager.findOne.mockImplementation(() =>
        Promise.resolve(criarTransacao()),
      );
      await expect(
        service.atualizar(TRANSACAO_ID, {
          tipo: TipoTransacao.TRANSFERENCIA,
          contaDestinoId: CONTA_2_ID,
        }),
      ).rejects.toThrow('Transferência não tem categoria.');
    });

    it('não revalida referências inalteradas (conta já arquivada)', async () => {
      const { service, manager } = setup();
      manager.findOne.mockImplementation((e: unknown) =>
        Promise.resolve(
          e === Conta ? conta({ arquivada: true }) : criarTransacao(),
        ),
      );
      await expect(
        service.atualizar(TRANSACAO_ID, { descricao: 'Nova' }),
      ).resolves.toBeDefined();
    });

    it('retorna 404 quando a transação não existe na carteira', async () => {
      const { service, manager } = setup();
      manager.findOne.mockImplementation(() => Promise.resolve(null));
      await expect(service.atualizar(TRANSACAO_ID, {})).rejects.toThrow(
        'Transação não encontrada.',
      );
    });
  });
});
