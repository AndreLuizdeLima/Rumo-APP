import '../../data/repositories/carteiras_repository.dart';
import '../../data/repositories/lancamentos_repository.dart';
import '../../data/repositories/perfil_repository.dart';
import '../../data/repositories/saldos_alterados.dart';
import '../../domain/models/carteira.dart';
import '../../domain/models/lancamento.dart';
import '../../domain/models/dinheiro.dart';
import '../../domain/models/usuario.dart';
import '../../utils/result.dart';
import '../core/viewmodel.dart';

class CarteirasViewModel extends ViewModel {
  CarteirasViewModel(
    this.repository,
    this.lancamentos,
    this.perfil,
    this.sinal,
  ) {
    sinal.addListener(carregar);
    carregar();
  }
  final CarteirasRepository repository;
  final LancamentosRepository lancamentos;
  final PerfilRepository perfil;
  final SaldosAlterados sinal;
  List<Carteira> carteiras = [];
  List<Lancamento> recentes = [];
  Usuario? usuario;
  Dinheiro? variacaoPendente;
  bool saldoDisponivel = false;
  int _pedido = 0;
  Dinheiro get total => carteiras
      .where((c) => c.incluirNoSaldoTotal)
      .fold(Dinheiro.zero, (s, c) => s + c.saldo);
  Future<void> atualizar() async {
    await repository.sync.atualizar();
    if (!descartada) await carregar();
  }

  Future<void> carregar() async {
    final pedido = ++_pedido;
    carregando = true;
    erro = null;
    avisar();
    final lista = await repository.listar();
    final ultimos = await lancamentos.listar(limite: 5);
    final pessoa = await perfil.carregar();
    final contas = switch (lista) {
      Ok(:final valor) => valor,
      _ => <Carteira>[],
    };
    final pendente = await lancamentos.saldoPendente(
      contas
          .where((c) => !c.arquivada && c.incluirNoSaldoTotal)
          .map((c) => c.id)
          .toSet(),
    );
    if (descartada || pedido != _pedido) return;
    saldoDisponivel = lista is Ok<List<Carteira>> || saldoDisponivel;
    variacaoPendente = switch (pendente) {
      Ok(:final valor) => valor,
      _ => null,
    };
    switch (lista) {
      case Ok(:final valor):
        carteiras = valor.where((c) => !c.arquivada).toList();
      case Erro(:final falha):
        falhar(falha);
    }
    switch (ultimos) {
      case Ok(:final valor):
        recentes = valor.itens;
      case Erro(:final falha):
        falhar(falha);
    }
    switch (pessoa) {
      case Ok(:final valor):
        usuario = valor;
      case Erro(:final falha):
        falhar(falha);
    }
    carregando = false;
    avisar();
  }

  @override
  void dispose() {
    sinal.removeListener(carregar);
    super.dispose();
  }
}
