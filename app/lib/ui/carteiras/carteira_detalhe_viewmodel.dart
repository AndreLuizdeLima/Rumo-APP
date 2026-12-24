import '../../data/repositories/carteiras_repository.dart';
import '../../data/repositories/lancamentos_repository.dart';
import '../../data/repositories/tipos_repository.dart';
import '../../data/repositories/saldos_alterados.dart';
import '../../domain/models/carteira.dart';
import '../../domain/models/dinheiro.dart';
import '../../domain/models/lancamento.dart';
import '../../domain/models/tipo.dart';
import '../../utils/result.dart';
import '../core/viewmodel.dart';

class CarteiraDetalheViewModel extends ViewModel {
  CarteiraDetalheViewModel(
    this.id,
    this.carteiras,
    this.repository,
    this.tiposRepository,
    this.sinal,
  ) {
    sinal.addListener(carregar);
    carregar();
  }
  final String id;
  final CarteirasRepository carteiras;
  final LancamentosRepository repository;
  final TiposRepository tiposRepository;
  final SaldosAlterados sinal;
  Carteira? carteira;
  Dinheiro? variacaoPendente;
  List<Lancamento> itens = [];
  List<Tipo> tipos = [];
  int pagina = 1, _pedido = 0;
  bool temMais = false, carregandoMais = false;
  String? erroPagina;
  String? nomeTipo(String? id) =>
      tipos.where((t) => t.id == id).firstOrNull?.nome;
  Future<void> atualizar() async {
    await repository.sync.atualizar();
    if (!descartada) await carregar();
  }

  Future<void> carregar() async {
    final pedido = ++_pedido;
    carregando = true;
    erro = null;
    erroPagina = null;
    avisar();
    final lista = await carteiras.listar();
    final lancs = await repository.listar(carteiraId: id);
    final tiposResult = await tiposRepository.listar();
    final pendente = await repository.saldoPendente({id});
    if (descartada || pedido != _pedido) return;
    variacaoPendente = switch (pendente) {
      Ok(:final valor) => valor,
      _ => null,
    };
    switch (lista) {
      case Ok(:final valor):
        carteira = valor.where((c) => c.id == id).firstOrNull;
        if (carteira == null) erro = 'Carteira não encontrada.';
      case Erro(:final falha):
        falhar(falha);
    }
    switch (lancs) {
      case Ok(:final valor):
        itens = valor.itens;
        temMais = valor.temMais;
        pagina = 1;
      case Erro(:final falha):
        falhar(falha);
    }
    switch (tiposResult) {
      case Ok(:final valor):
        tipos = valor;
      case Erro(:final falha):
        falhar(falha);
    }
    carregando = false;
    avisar();
  }

  Future<void> mais() async {
    if (carregando || carregandoMais || !temMais) return;
    final pedido = _pedido;
    carregandoMais = true;
    erroPagina = null;
    avisar();
    final result = await repository.listar(carteiraId: id, pagina: pagina + 1);
    if (descartada) return;
    if (pedido == _pedido) {
      switch (result) {
        case Ok(:final valor):
          final ids = itens.map((l) => l.id).toSet();
          itens.addAll(valor.itens.where((l) => !ids.contains(l.id)));
          temMais = valor.temMais;
          pagina++;
        case Erro(:final falha):
          erroPagina = falha.mensagem;
      }
    }
    carregandoMais = false;
    avisar();
  }

  @override
  void dispose() {
    sinal.removeListener(carregar);
    super.dispose();
  }
}
