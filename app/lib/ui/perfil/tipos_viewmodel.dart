import 'package:uuid/uuid.dart';
import '../../data/repositories/tipos_repository.dart';
import '../../domain/models/tipo.dart';
import '../../utils/result.dart';
import '../core/viewmodel.dart';

class TiposViewModel extends ViewModel {
  TiposViewModel(this.repository) {
    carregar();
  }
  final TiposRepository repository;
  List<Tipo> tipos = [];
  String? erroFormulario;
  bool emUso = false;
  String _novoId = const Uuid().v4();
  String? _ultimoConteudo;
  List<Tipo> de(String sentido) =>
      tipos.where((t) => !t.arquivado && t.sentido == sentido).toList();
  void iniciarFormulario() {
    erroFormulario = null;
    emUso = false;
    _novoId = const Uuid().v4();
    _ultimoConteudo = null;
  }

  Future<void> atualizar() async {
    await repository.sync.atualizar();
    if (!descartada) await carregar();
  }

  Future<void> carregar() async {
    carregando = true;
    erro = null;
    avisar();
    final r = await repository.listar();
    if (descartada) return;
    switch (r) {
      case Ok(:final valor):
        tipos = valor;
      case Erro(:final falha):
        falhar(falha);
    }
    carregando = false;
    avisar();
  }

  Future<bool> salvar(String nome, String sentido, {Tipo? anterior}) async {
    if (salvando) return false;
    erroFormulario = null;
    final texto = nome.trim();
    if (texto.isEmpty || texto.length > 60) {
      erroFormulario = 'Informe um nome com até 60 caracteres.';
      avisar();
      return false;
    }
    if (de(sentido).any(
      (t) =>
          t.id != anterior?.id && t.nome.toLowerCase() == texto.toLowerCase(),
    )) {
      erroFormulario = 'Já existe um tipo com esse nome.';
      avisar();
      return false;
    }
    final conteudo = '${sentido}_$texto';
    if (_ultimoConteudo != null && _ultimoConteudo != conteudo)
      _novoId = const Uuid().v4();
    _ultimoConteudo = conteudo;
    return executar(() async {
      final r = await repository.salvar({
        'nome': texto,
        if (anterior == null) ...{'id': _novoId, 'tipo': sentido},
      }, anterior: anterior);
      switch (r) {
        case Ok():
          await carregar();
          return const Ok<void>(null);
        case Erro(:final falha):
          erroFormulario = falha.mensagem;
          if (falha.conflito) await carregar();
          return Erro<void>(falha);
      }
    });
  }

  Future<bool> remover(Tipo tipo, {bool arquivar = false}) =>
      executar(() async {
        final r = await repository.remover(tipo, arquivar: arquivar);
        if (r case Erro(:final falha)) {
          emUso = falha.status == 409 && !falha.conflito;
          erroFormulario = falha.mensagem;
          if (falha.conflito) await carregar();
        } else {
          await carregar();
        }
        return r;
      });
}
