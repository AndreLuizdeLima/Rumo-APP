import 'package:uuid/uuid.dart';
import '../../data/repositories/carteiras_repository.dart';
import '../../domain/models/carteira.dart';
import '../../domain/models/dinheiro.dart';
import '../../utils/result.dart';
import '../core/viewmodel.dart';

class CarteiraFormViewModel extends ViewModel {
  CarteiraFormViewModel(this.repository, {this.id}) {
    if (id != null) carregar();
  }
  final CarteirasRepository repository;
  final String? id;
  final String novoId = const Uuid().v4();
  Carteira? anterior;
  String nome = '', tipo = 'CORRENTE', saldo = '', cor = '#7C3AED';
  String? bancoCodigo, bancoNome;
  bool incluir = true, emUso = false;
  void alterarTipo(String valor) {
    tipo = valor;
    if (tipo == 'DINHEIRO') {
      bancoCodigo = null;
      bancoNome = null;
    }
    avisar();
  }

  void banco(String? codigo, String? nome) {
    bancoCodigo = codigo;
    bancoNome = nome;
    avisar();
  }

  void mudarCor(String valor) {
    cor = valor;
    avisar();
  }

  void mudarInclusao(bool valor) {
    incluir = valor;
    avisar();
  }

  Future<void> carregar() async {
    carregando = true;
    erro = null;
    avisar();
    final result = await repository.buscar(id!);
    if (descartada) return;
    switch (result) {
      case Ok(:final valor):
        anterior = valor;
        nome = valor.nome;
        tipo = valor.tipo;
        cor = valor.cor ?? cor;
        bancoCodigo = valor.bancoCodigo;
        bancoNome = valor.bancoNome;
        incluir = valor.incluirNoSaldoTotal;
        revisao++;
      case Erro(:final falha):
        falhar(falha);
    }
    carregando = false;
    avisar();
  }

  Future<bool> salvar() async {
    campos = {};
    if (nome.trim().isEmpty || nome.trim().length > 100)
      campos['nome'] = 'Informe um nome com até 100 caracteres.';
    Dinheiro valor = Dinheiro.zero;
    try {
      if (saldo.trim().isNotEmpty) valor = Dinheiro.digitado(saldo);
    } catch (_) {
      campos['saldo'] = 'Informe um saldo válido, zero ou positivo.';
    }
    if (bancoNome != null && bancoNome!.length > 100)
      campos['banco'] = 'Use até 100 caracteres.';
    avisar();
    if (campos.isNotEmpty || (id != null && anterior == null)) return false;
    return executar(() async {
      final result = await repository.salvar({
        if (anterior == null) 'id': novoId,
        'nome': nome.trim(),
        'tipo': tipo,
        'cor': cor,
        'incluirNoSaldoTotal': incluir,
        'bancoCodigo': tipo == 'DINHEIRO' ? null : bancoCodigo,
        'bancoNome': tipo == 'DINHEIRO' ? null : bancoNome,
        if (anterior == null) 'saldoInicial': valor.decimal,
      }, anterior: anterior);
      if (result case Erro(:final falha) when falha.conflito) {
        await carregar();
      }
      return result;
    });
  }

  Future<bool> remover({bool arquivar = false}) => executar(() async {
    final result = await repository.remover(anterior!, arquivar: arquivar);
    if (result case Erro(:final falha)) {
      if (falha.status == 409 && !falha.conflito) emUso = true;
      if (falha.conflito) await carregar();
    }
    return result;
  });
}
