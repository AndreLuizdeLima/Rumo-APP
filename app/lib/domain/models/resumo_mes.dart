import 'dinheiro.dart';
import 'lancamento.dart';

class ResumoMes {
  ResumoMes({required this.mes, required List<Lancamento> lancamentos}) {
    final validos = lancamentos
        .where((l) => !l.transferencia && !l.inicial)
        .toList();
    quantidade = validos.length;
    for (final l in validos) {
      if (l.tipo == 'ENTRADA') {
        entradas = entradas + l.valor;
      } else {
        saidas = saidas + l.valor;
        gastos[l.tipoId] = (gastos[l.tipoId] ?? Dinheiro.zero) + l.valor;
        maiores.add(l);
      }
    }
    maiores.sort((a, b) => b.valor.compareTo(a.valor));
    if (maiores.length > 3) maiores.removeRange(3, maiores.length);
  }
  final DateTime mes;
  int quantidade = 0;
  Dinheiro entradas = Dinheiro.zero, saidas = Dinheiro.zero;
  Dinheiro get resultado => entradas - saidas;
  final Map<String?, Dinheiro> gastos = {};
  final List<Lancamento> maiores = [];
  List<MapEntry<String?, Dinheiro>> get gastosOrdenados =>
      gastos.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  int percentual(Dinheiro valor) => saidas.centavos == 0
      ? 0
      : ((BigInt.from(valor.centavos) * BigInt.from(100) +
                    BigInt.from(saidas.centavos) ~/ BigInt.two) ~/
                BigInt.from(saidas.centavos))
            .toInt();
}
