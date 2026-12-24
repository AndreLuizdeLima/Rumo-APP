import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/perfil_repository.dart';
import '../../data/repositories/tema_repository.dart';
import '../../data/repositories/tipos_repository.dart';
import '../../data/repositories/saldos_alterados.dart';
import '../../domain/models/usuario.dart';
import '../../domain/models/preferencia_tema.dart';
import '../../utils/result.dart';
import '../core/viewmodel.dart';

class PerfilViewModel extends ViewModel {
  PerfilViewModel(
    this.repository,
    this.auth,
    this.tema,
    this.tipos,
    this.sinal,
  ) {
    sinal.addListener(carregar);
    tema.addListener(avisar);
    carregar();
  }
  final PerfilRepository repository;
  final AuthRepository auth;
  final TemaRepository tema;
  final TiposRepository tipos;
  final SaldosAlterados sinal;
  Usuario? usuario;
  int quantidadeTipos = 0, _pedido = 0;
  String? erroFormulario;
  PreferenciaTema get aparencia => tema.preferencia;
  Future<void> atualizar() async {
    await repository.sync.atualizar();
    if (!descartada) await carregar();
  }

  Future<void> carregar() async {
    final pedido = ++_pedido;
    carregando = true;
    erro = null;
    avisar();
    final r = await repository.carregar();
    final t = await tipos.listar();
    if (descartada || pedido != _pedido) return;
    switch (r) {
      case Ok(:final valor):
        usuario = valor;
        auth.usuario = valor;
      case Erro(:final falha):
        falhar(falha);
    }
    switch (t) {
      case Ok(:final valor):
        quantidadeTipos = valor.where((t) => !t.arquivado).length;
      case Erro(:final falha):
        falhar(falha);
    }
    carregando = false;
    avisar();
  }

  void iniciarFormulario() {
    erroFormulario = null;
  }

  Future<bool> mudarTema(PreferenciaTema valor) =>
      executar(() => tema.alterar(valor));
  Future<bool> sair() => executar(auth.sair);
  Future<bool> excluir(String senha, {required void Function() aoConfirmar}) {
    if (senha.isEmpty) {
      erroFormulario = 'Informe sua senha.';
      avisar();
      return Future.value(false);
    }
    erroFormulario = null;
    final geracao = auth.sessao.geracao;
    return executar(() async {
      final resultado = await repository.excluir(senha);
      if (resultado is Erro<void>) return resultado;
      if (geracao != auth.sessao.geracao) return const Ok<void>(null);
      aoConfirmar();
      return auth.sair(contaExcluida: true);
    }, aoFalhar: (falha) => erroFormulario = falha.mensagem);
  }

  Future<bool> salvarNome(String nome) {
    if (nome.trim().isEmpty || nome.trim().length > 100) {
      erroFormulario = 'Informe um nome com até 100 caracteres.';
      avisar();
      return Future.value(false);
    }
    return executar(() async {
      final r = await repository.salvar(nome);
      switch (r) {
        case Ok(:final valor):
          usuario = valor;
          auth.usuario = valor;
          sinal.avisar();
          return const Ok<void>(null);
        case Erro(:final falha):
          erroFormulario = falha.mensagem;
          return Erro<void>(falha);
      }
    });
  }

  Future<bool> alterarSenha(String atual, String nova) {
    if (atual.isEmpty || nova.length < 8 || nova.length > 200) {
      erroFormulario =
          'Informe a senha atual e uma nova senha com 8 a 200 caracteres.';
      avisar();
      return Future.value(false);
    }
    erroFormulario = null;
    return executar(
      () => repository.alterarSenha(atual, nova),
      aoFalhar: (falha) => erroFormulario = falha.mensagem,
    );
  }

  @override
  void dispose() {
    sinal.removeListener(carregar);
    tema.removeListener(avisar);
    super.dispose();
  }
}
