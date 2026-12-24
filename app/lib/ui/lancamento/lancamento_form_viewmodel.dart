import 'package:uuid/uuid.dart';
import '../../data/repositories/carteiras_repository.dart';
import '../../data/repositories/lancamentos_repository.dart';
import '../../data/repositories/tipos_repository.dart';
import '../../data/services/preferencias_storage.dart';
import '../../domain/models/carteira.dart';
import '../../domain/models/tipo.dart';
import '../../domain/models/lancamento.dart';
import '../../domain/models/dinheiro.dart';
import '../../utils/result.dart';
import '../../utils/formatadores.dart';
import '../core/viewmodel.dart';

class LancamentoFormViewModel extends ViewModel {
  LancamentoFormViewModel(
    this.repository,
    this.carteirasRepository,
    this.tiposRepository,
    this.preferencias, {
    this.id,
    String modo = 'SAIDA',
    String? carteiraId,
  }) {
    this.modo = ['SAIDA', 'ENTRADA', 'TRANSFERENCIA'].contains(modo)
        ? modo
        : 'SAIDA';
    _preferida = carteiraId ?? preferencias.ultimaCarteira;
    carregar();
  }
  final LancamentosRepository repository;
  final CarteirasRepository carteirasRepository;
  final TiposRepository tiposRepository;
  final PreferenciasStorage preferencias;
  final String? id;
  final String novoId = const Uuid().v4();
  String? _preferida;
  Lancamento? anterior;
  List<Carteira> carteiras = [];
  List<Tipo> tipos = [];
  String modo = 'SAIDA', valor = '', descricao = '';
  String? origemId, destinoId, tipoId;
  DateTime data = hojeSaoPaulo();
  String? mensagemSucesso;
  bool criandoTipo = false, dadosProntos = false;
  String? erroTipo;
  String nomeNovoTipo = '';
  void prepararNovoTipo() {
    nomeNovoTipo = '';
    erroTipo = null;
  }

  String _tipoNovoId = const Uuid().v4();
  String? _tipoNovoConteudo;
  bool get corrigindo => anterior?.erroSincronizacao != null;
  bool get transferencia => modo == 'TRANSFERENCIA';
  bool get exigeTipo => !transferencia && anterior?.inicial != true;
  List<Tipo> get tiposCompativeis => tipos
      .where(
        (t) =>
            !t.arquivado &&
            t.sentido == (modo == 'SAIDA' ? 'DESPESA' : 'RECEITA'),
      )
      .toList();
  List<Tipo> buscarTiposCompativeis(String busca) {
    final termo = busca.trim().toLowerCase();
    return tiposCompativeis
        .where((tipo) => tipo.nome.toLowerCase().contains(termo))
        .toList();
  }

  List<Carteira> get carteirasSelecionaveis => carteiras
      .where(
        (c) =>
            !c.arquivada ||
            (!corrigindo &&
                (c.id == anterior?.carteiraOrigemId ||
                    c.id == anterior?.carteiraDestinoId)),
      )
      .toList();
  Future<void> carregar() async {
    carregando = true;
    erro = null;
    dadosProntos = false;
    avisar();
    final cs = await carteirasRepository.listar();
    final ts = await tiposRepository.listar();
    Lancamento? registro;
    if (id != null) {
      final r = await repository.buscar(id!);
      switch (r) {
        case Ok(:final valor):
          registro = valor;
        case Erro(:final falha):
          falhar(falha);
      }
    }
    if (descartada) return;
    switch (cs) {
      case Ok(:final valor):
        carteiras = valor;
      case Erro(:final falha):
        falhar(falha);
    }
    switch (ts) {
      case Ok(:final valor):
        tipos = valor;
      case Erro(:final falha):
        falhar(falha);
    }
    if (registro != null) {
      anterior = registro;
      modo = registro.tipo;
      valor = registro.valor.entrada;
      descricao = registro.descricao;
      origemId = registro.carteiraOrigemId;
      destinoId = registro.carteiraDestinoId;
      tipoId = registro.tipoId;
      data = DateTime.parse(registro.data);
      revisao++;
      if (corrigindo) {
        if (!carteirasSelecionaveis.any((c) => c.id == origemId))
          origemId = null;
        if (!carteirasSelecionaveis.any((c) => c.id == destinoId))
          destinoId = null;
        if (!tiposCompativeis.any((t) => t.id == tipoId)) tipoId = null;
      }
    } else if (id == null) {
      final ativas = carteiras.where((c) => !c.arquivada).toList();
      final preferida =
          ativas.where((c) => c.id == _preferida).firstOrNull?.id ??
          ativas.firstOrNull?.id;
      origemId ??= preferida;
      destinoId ??= preferida;
      if (transferencia && origemId == destinoId)
        destinoId = ativas.where((c) => c.id != origemId).firstOrNull?.id;
    }
    dadosProntos = erro == null;
    carregando = false;
    avisar();
  }

  void mudarModo(String v) {
    if (id != null || salvando) return;
    modo = v;
    tipoId = null;
    campos = {};
    if (transferencia && origemId == destinoId)
      destinoId = carteiras
          .where((c) => !c.arquivada && c.id != origemId)
          .firstOrNull
          ?.id;
    avisar();
  }

  void selecionarOrigem(String? v) {
    origemId = v;
    if (transferencia && destinoId == v) destinoId = null;
    avisar();
  }

  void selecionarDestino(String? v) {
    destinoId = v;
    avisar();
  }

  void selecionarTipo(String? v) {
    tipoId = v;
    avisar();
  }

  void selecionarData(DateTime v) {
    data = DateTime(v.year, v.month, v.day);
    avisar();
  }

  Future<bool> novoTipo(String nome) async {
    if (criandoTipo || salvando) return false;
    erroTipo = null;
    final texto = nome.trim();
    if (texto.isEmpty || texto.length > 60) {
      erroTipo = 'Informe um nome com até 60 caracteres.';
      avisar();
      return false;
    }
    if (tiposCompativeis.any(
      (t) => t.nome.toLowerCase() == texto.toLowerCase(),
    )) {
      erroTipo = 'Já existe um tipo com esse nome.';
      avisar();
      return false;
    }
    final conteudo = '${modo}_$texto';
    if (_tipoNovoConteudo != null && _tipoNovoConteudo != conteudo)
      _tipoNovoId = const Uuid().v4();
    _tipoNovoConteudo = conteudo;
    criandoTipo = true;
    avisar();
    final result = await tiposRepository.salvar({
      'id': _tipoNovoId,
      'nome': texto,
      'tipo': modo == 'SAIDA' ? 'DESPESA' : 'RECEITA',
    });
    if (descartada) return false;
    criandoTipo = false;
    switch (result) {
      case Ok(:final valor):
        tipos.add(valor);
        tipoId = valor.id;
        _tipoNovoId = const Uuid().v4();
        _tipoNovoConteudo = null;
        avisar();
        return true;
      case Erro(:final falha):
        erroTipo = falha.mensagem;
        avisar();
        return false;
    }
  }

  Future<bool> salvar() async {
    if (!dadosProntos || salvando || criandoTipo) return false;
    campos = {};
    erro = null;
    Dinheiro dinheiro = Dinheiro.zero;
    try {
      dinheiro = Dinheiro.digitado(valor);
      if (dinheiro.centavos <= 0)
        campos['valor'] = 'Informe um valor maior que zero.';
    } catch (_) {
      campos['valor'] = 'Informe um valor com até 2 casas decimais.';
    }
    if (data.isAfter(hojeSaoPaulo()))
      campos['data'] = 'A data não pode ser futura.';
    if (modo != 'ENTRADA' && origemId == null)
      campos['origem'] = 'Escolha uma carteira.';
    if (modo != 'SAIDA' && destinoId == null)
      campos['destino'] = 'Escolha uma carteira.';
    if (transferencia && origemId == destinoId)
      campos['destino'] = 'Escolha uma carteira diferente da origem.';
    if (exigeTipo && tipoId == null) campos['tipo'] = 'Escolha um tipo.';
    final desc = descricao.trim().isNotEmpty
        ? descricao.trim()
        : transferencia
        ? 'Transferência para ${carteiras.where((c) => c.id == destinoId).firstOrNull?.nome ?? ''}'
        : '';
    if (desc.isEmpty || desc.length > 255)
      campos['descricao'] = 'Informe uma descrição com até 255 caracteres.';
    avisar();
    if (campos.isNotEmpty) return false;
    return executar(() async {
      final result = await repository.salvar({
        if (anterior == null || corrigindo) 'id': novoId,
        'tipo': modo,
        'valor': dinheiro.decimal,
        'descricao': desc,
        'data': dataIso(data),
        'contaOrigemId': modo == 'ENTRADA' ? null : origemId,
        'contaDestinoId': modo == 'SAIDA' ? null : destinoId,
        'categoriaId': transferencia ? null : tipoId,
      }, anterior: anterior);
      if (result case Erro(:final falha)) {
        if (falha.conflito) {
          await carregar();
        } else if (falha.status == 400) {
          // Mantém valor e descrição, mas atualiza opções arquivadas em outro aparelho.
          final cs = await carteirasRepository.listar();
          if (cs case Ok(:final valor)) carteiras = valor;
          final ts = await tiposRepository.listar();
          if (ts case Ok(:final valor)) tipos = valor;
          if (!carteiras.any((c) => c.id == origemId && !c.arquivada))
            origemId = null;
          if (!carteiras.any((c) => c.id == destinoId && !c.arquivada))
            destinoId = null;
          if (!tiposCompativeis.any((t) => t.id == tipoId)) tipoId = null;
        }
        return Erro<void>(falha);
      }
      final usada = modo == 'ENTRADA' ? destinoId : origemId;
      if (usada != null) {
        try {
          await preferencias.salvarCarteira(usada);
        } catch (_) {
          /* Lançamento já confirmado; não reenviar por falha de preferência. */
        }
      }
      if (result case Ok(valor: SituacaoSalvamento.pendente)) {
        mensagemSucesso =
            'Lançamento salvo no aparelho. Sincronização pendente.';
        return const Ok<void>(null);
      }
      final saldos = await carteirasRepository.listar();
      mensagemSucesso = anterior == null
          ? 'Lançamento salvo.'
          : 'Lançamento atualizado.';
      if (saldos case Ok(:final valor)) {
        if (transferencia) {
          final a = valor.where((c) => c.id == origemId).firstOrNull;
          final b = valor.where((c) => c.id == destinoId).firstOrNull;
          if (a != null && b != null)
            mensagemSucesso =
                'Transferência feita. ${a.nome}: ${a.saldo.formatado} · ${b.nome}: ${b.saldo.formatado}';
        } else {
          final c = valor.where((c) => c.id == usada).firstOrNull;
          if (c != null)
            mensagemSucesso =
                '${mensagemSucesso!} Saldo ${c.nome}: ${c.saldo.formatado}';
        }
      }
      return const Ok<void>(null);
    });
  }
}
