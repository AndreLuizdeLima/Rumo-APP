import 'dinheiro.dart';

class Carteira {
  const Carteira({
    required this.id,
    required this.nome,
    required this.tipo,
    required this.atualizadoEm,
    this.bancoCodigo,
    this.bancoNome,
    this.cor,
    this.arquivada = false,
    this.incluirNoSaldoTotal = true,
    this.saldo = Dinheiro.zero,
  });
  final String id, nome, tipo, atualizadoEm;
  final String? bancoCodigo, bancoNome, cor;
  final bool arquivada, incluirNoSaldoTotal;
  final Dinheiro saldo;
  String get tipoNome =>
      const {
        'CORRENTE': 'Corrente',
        'POUPANCA': 'Poupança',
        'DINHEIRO': 'Dinheiro',
        'INVESTIMENTO': 'Investimento',
      }[tipo] ??
      tipo;
}
