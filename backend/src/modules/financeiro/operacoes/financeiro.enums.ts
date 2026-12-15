export enum TipoConta {
  CORRENTE = 'CORRENTE',
  POUPANCA = 'POUPANCA',
  DINHEIRO = 'DINHEIRO',
  INVESTIMENTO = 'INVESTIMENTO',
}

export enum TipoCategoria {
  RECEITA = 'RECEITA',
  DESPESA = 'DESPESA',
}

export enum TipoTransacao {
  ENTRADA = 'ENTRADA',
  SAIDA = 'SAIDA',
  TRANSFERENCIA = 'TRANSFERENCIA',
}

export enum OrigemTransacao {
  MANUAL = 'MANUAL',
  SALDO_INICIAL = 'SALDO_INICIAL',
  AJUSTE = 'AJUSTE',
}
