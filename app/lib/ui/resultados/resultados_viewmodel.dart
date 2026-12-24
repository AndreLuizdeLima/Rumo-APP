import '../../data/repositories/resultados_repository.dart';
import '../../data/repositories/tipos_repository.dart';
import '../../data/repositories/saldos_alterados.dart';
import '../../domain/models/resumo_mes.dart';
import '../../domain/models/tipo.dart';
import '../../utils/result.dart';
import '../../utils/formatadores.dart';
import '../core/viewmodel.dart';

class ResultadosViewModel extends ViewModel {
  ResultadosViewModel(this.repository, this.tiposRepository, this.sinal) {
    sinal.addListener(carregar);
    carregar();
  }
  final ResultadosRepository repository;
  final TiposRepository tiposRepository;
  final SaldosAlterados sinal;
  DateTime mes = DateTime(hojeSaoPaulo().year, hojeSaoPaulo().month);
  List<ResumoMes> meses = [];
  List<Tipo> tipos = [];
  int _pedido = 0;
  ResumoMes? get atual => meses.lastOrNull;
  bool get podeAvancar {
    final hoje = hojeSaoPaulo();
    return mes.isBefore(DateTime(hoje.year, hoje.month));
  }

  String nomeTipo(String? id) =>
      tipos.where((t) => t.id == id).firstOrNull?.nome ?? 'Sem tipo';
  void mudarMes(int diferenca) {
    final proximo = DateTime(mes.year, mes.month + diferenca);
    final hoje = hojeSaoPaulo();
    if (proximo.isAfter(DateTime(hoje.year, hoje.month)) || proximo.year < 1900)
      return;
    mes = proximo;
    carregar();
  }

  Future<void> atualizar() async {
    await repository.lancamentos.sync.atualizar();
    if (!descartada) await carregar();
  }

  Future<void> carregar() async {
    final pedido = ++_pedido;
    final escolhido = mes;
    carregando = true;
    erro = null;
    avisar();
    final resultados = await Future.wait([
      for (final i in [-2, -1, 0])
        repository.carregar(DateTime(escolhido.year, escolhido.month + i)),
    ]);
    final ts = await tiposRepository.listar();
    if (descartada || pedido != _pedido) return;
    final novos = <ResumoMes>[];
    for (final (indice, resultado) in resultados.indexed) {
      switch (resultado) {
        case Ok(:final valor):
          novos.add(valor);
        case Erro(:final falha):
          if (indice == resultados.length - 1 ||
              !falha.historicoNaoSincronizado) {
            falhar(falha);
          }
      }
    }
    switch (ts) {
      case Ok(:final valor):
        tipos = valor;
      case Erro(:final falha):
        falhar(falha);
    }
    if (erro == null) meses = novos;
    carregando = false;
    avisar();
  }

  @override
  void dispose() {
    sinal.removeListener(carregar);
    super.dispose();
  }
}
