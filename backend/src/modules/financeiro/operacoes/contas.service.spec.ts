import {
  afterEach,
  beforeEach,
  describe,
  expect,
  it,
  jest,
} from '@jest/globals';
import { ConflictException } from '@nestjs/common';
import { ContasService } from './contas.service';
import { Conta } from './entities/conta.entity';
import { Transacao } from './entities/transacao.entity';
import { OrigemTransacao, TipoConta, TipoTransacao } from './financeiro.enums';
import {
  CONTA_ID,
  criarCarteiraSimulada,
  criarManagerSimulado,
  fixarHoje,
} from './testing/financeiro-test.helper';

function setup() {
  const { manager, qb, em } = criarManagerSimulado();
  const { carteira, contexto } = criarCarteiraSimulada(em);
  manager.findOneByOrFail.mockImplementation(() =>
    Promise.resolve(Object.assign(new Conta(), { id: CONTA_ID })),
  );
  return { service: new ContasService(carteira, contexto), manager, qb };
}

describe('ContasService', () => {
  beforeEach(fixarHoje);
  afterEach(() => jest.useRealTimers());

  it('gera transação SALDO_INICIAL na data de hoje quando saldoInicial > 0', async () => {
    const { service, manager } = setup();
    await service.criar({
      id: CONTA_ID,
      nome: 'Banco',
      tipo: TipoConta.CORRENTE,
      saldoInicial: '1500.5',
    });
    expect(manager.insert).toHaveBeenCalledWith(
      Transacao,
      expect.objectContaining({
        tipo: TipoTransacao.ENTRADA,
        origem: OrigemTransacao.SALDO_INICIAL,
        contaDestinoId: CONTA_ID,
        valor: '1500.50',
        data: '2026-12-14',
      }),
    );
  });

  it('não gera transação com saldo inicial zero', async () => {
    const { service, manager } = setup();
    await service.criar({
      nome: 'Banco',
      tipo: TipoConta.CORRENTE,
      saldoInicial: '0',
    });
    expect(manager.insert).toHaveBeenCalledTimes(1);
    expect(manager.insert).toHaveBeenCalledWith(Conta, expect.anything());
  });

  it('conta com transações só pode ser arquivada', async () => {
    const { service, manager, qb } = setup();
    manager.findOne.mockImplementation(() => Promise.resolve(new Conta()));
    qb.getExists.mockImplementation(() => Promise.resolve(true));
    await expect(service.excluir(CONTA_ID)).rejects.toBeInstanceOf(
      ConflictException,
    );
    expect(manager.softDelete).not.toHaveBeenCalled();
  });

  it('conta sem transações é excluída (soft)', async () => {
    const { service, manager } = setup();
    manager.findOne.mockImplementation(() => Promise.resolve(new Conta()));
    await service.excluir(CONTA_ID);
    expect(manager.softDelete).toHaveBeenCalledWith(Conta, CONTA_ID);
  });
});
