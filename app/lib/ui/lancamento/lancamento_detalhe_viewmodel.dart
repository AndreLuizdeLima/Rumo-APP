import '../../data/repositories/lancamentos_repository.dart';
import '../../data/repositories/carteiras_repository.dart';
import '../../data/repositories/tipos_repository.dart';
import '../../domain/models/lancamento.dart';
import '../../domain/models/carteira.dart';
import '../../domain/models/tipo.dart';
import '../../utils/result.dart';
import '../core/viewmodel.dart';

class LancamentoDetalheViewModel extends ViewModel {
  LancamentoDetalheViewModel(
    this.id,
    this.repository,
    this.carteirasRepository,
    this.tiposRepository,
  ) {
    repository.sinal.addListener(carregar);
    carregar();
  }
  final String id;
  final LancamentosRepository repository;
  final CarteirasRepository carteirasRepository;
  final TiposRepository tiposRepository;
  Lancamento? item;
  int _pedido = 0;
  List<Carteira> carteiras = [];
  List<Tipo> tipos = [];
  String carteiraNome(String? id) =>
      carteiras.where((c) => c.id == id).firstOrNull?.nome ??
      'Carteira indisponível';
  String get tipoNome =>
      tipos.where((t) => t.id == item?.tipoId).firstOrNull?.nome ??
      (item?.inicial == true ? 'Saldo inicial' : 'Sem tipo');
  Future<void> carregar() async {
    final pedido = ++_pedido;
    carregando = true;
    erro = null;
    avisar();
    final r = await repository.buscar(id);
    final c = await carteirasRepository.listar();
    final t = await tiposRepository.listar();
    if (descartada || pedido != _pedido) return;
    switch (r) {
      case Ok(:final valor):
        item = valor;
      case Erro(:final falha):
        falhar(falha);
    }
    switch (c) {
      case Ok(:final valor):
        carteiras = valor;
      case Erro(:final falha):
        falhar(falha);
    }
    switch (t) {
      case Ok(:final valor):
        tipos = valor;
      case Erro(:final falha):
        falhar(falha);
    }
    carregando = false;
    avisar();
  }

  @override
  void dispose() {
    repository.sinal.removeListener(carregar);
    super.dispose();
  }

  Future<bool> descartarRejeitado() =>
      executar(() => repository.descartarRejeitado(id));
  Future<bool> excluir() => executar(() => repository.excluir(id));
}
