import 'dinheiro.dart';

class Lancamento {
  const Lancamento({
    required this.id,
    required this.tipo,
    required this.descricao,
    required this.valor,
    required this.data,
    required this.atualizadoEm,
    required this.origem,
    this.carteiraOrigemId,
    this.carteiraDestinoId,
    this.tipoId,
    this.pendenteLocal = false,
    this.erroSincronizacao,
  });
  final String id, tipo, descricao, data, atualizadoEm, origem;
  final Dinheiro valor;
  final bool pendenteLocal;
  final String? erroSincronizacao;
  final String? carteiraOrigemId, carteiraDestinoId, tipoId;
  bool get transferencia => tipo == 'TRANSFERENCIA';
  bool get inicial => origem == 'SALDO_INICIAL';
  bool saidaDe(String? carteiraId) =>
      transferencia ? carteiraOrigemId == carteiraId : tipo == 'SAIDA';
}
