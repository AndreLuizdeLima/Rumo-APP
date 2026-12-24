import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

import '../../utils/erros.dart';
import '../../utils/formatadores.dart';
import '../repositories/saldos_alterados.dart';
import 'api_client.dart';
import 'dados_offline.dart';

class Sincronizacao extends ChangeNotifier with WidgetsBindingObserver {
  Sincronizacao(this.api, this.local, this.sinal);

  final ApiClient api;
  final DadosOffline? local;
  final SaldosAlterados sinal;
  Timer? _timer;
  Future<void>? _execucao;
  bool _repetir = false;
  bool _ativa = false;
  bool? disponivel;
  DateTime? atualizadoEm;
  int pendentes = 0;
  int rejeitados = 0;

  String? get escopo {
    final sessao = api.sessao;
    if (local == null || !sessao.autenticada || sessao.usuarioId == null)
      return null;
    return '${sessao.usuarioId}/${api.dio.options.baseUrl}/${sessao.carteiraId}';
  }

  void iniciar() {
    _ativa = true;
    WidgetsBinding.instance.addObserver(this);
    api.sessao.addListener(_sessaoAlterada);
    _agendar();
    unawaited(atualizar());
  }

  void _sessaoAlterada() {
    disponivel = null;
    atualizadoEm = null;
    pendentes = 0;
    rejeitados = 0;
    notifyListeners();
    unawaited(atualizar(repetir: true));
  }

  void _agendar() {
    _timer?.cancel();
    if (_ativa && local != null) {
      _timer = Timer.periodic(const Duration(seconds: 30), (_) {
        final ultima = atualizadoEm;
        if (pendentes > 0 ||
            disponivel != true ||
            ultima == null ||
            DateTime.now().difference(ultima) >= const Duration(minutes: 2)) {
          unawaited(atualizar());
        }
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _ativa = state == AppLifecycleState.resumed;
    _agendar();
    if (_ativa) unawaited(atualizar());
  }

  Future<void> atualizar({bool repetir = false}) {
    if (local == null || !api.sessao.autenticada) return Future.value();
    if (_execucao != null) {
      _repetir |= repetir;
      return _execucao!;
    }
    return _execucao = _executar().whenComplete(() => _execucao = null);
  }

  Future<void> _executar() async {
    do {
      _repetir = false;
      if (api.sessao.autenticada) await _ciclo();
    } while (_repetir);
  }

  Future<void> _ciclo() async {
    final sessao = api.sessao;
    final geracao = sessao.geracao;
    final db = local!;
    bool vigente() => sessao.autenticada && geracao == sessao.geracao;
    final opcoes = Options(
      extra: {'geracaoEsperada': geracao},
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
      sendTimeout: const Duration(seconds: 5),
    );
    Future<Json> objeto(String rota, {Json? filtro}) async =>
        (await api.dio.get<Json>(
          rota,
          queryParameters: filtro,
          options: opcoes,
        )).data!;
    Future<List<dynamic>> lista(String rota) async =>
        (await api.dio.get<List<dynamic>>(rota, options: opcoes)).data!;

    var mudou = false;
    try {
      if (escopo == null) {
        final perfil = await objeto('/usuarios/me');
        await sessao.identificar(perfil['id'] as String, geracao);
      }
      if (!vigente()) return;
      final chave = escopo!;
      final anterior = await db.ler(chave);
      atualizadoEm = DateTime.tryParse(
        anterior?['atualizadoEm'] as String? ?? '',
      );
      final fila = await db.fila(chave);
      _contar(fila);
      notifyListeners();
      final confirmados = <String>[];
      for (final item in fila) {
        if (!vigente()) return;
        final id = item['id'] as String;
        if (item['confirmado'] != null) {
          confirmados.add(id);
          continue;
        }
        if (item['erro'] != null) continue;
        try {
          final resposta = await api.dio.post<Json>(
            '/transacoes',
            data: jsonDecode(item['conteudo'] as String),
            options: opcoes,
          );
          if (!vigente()) return;
          await db.confirmar(chave, id, resposta.data!);
          confirmados.add(id);
          mudou = true;
        } on DioException catch (erro) {
          if (!vigente()) return;
          if (![
            400,
            403,
            404,
            409,
            412,
            422,
          ].contains(erro.response?.statusCode))
            rethrow;
          await db.rejeitar(chave, id, traduzirErro(erro).mensagem);
          mudou = true;
        }
      }

      final hoje = hojeSaoPaulo();
      final inicio = dataIso(DateTime(hoje.year, hoje.month - 2));
      final fim = dataIso(hoje);
      final transacoes = <String, dynamic>{};
      for (var pagina = 1; vigente(); pagina++) {
        final resultado = await objeto(
          '/transacoes',
          filtro: {
            'page': pagina,
            'limit': 100,
            'dataInicial': inicio,
            'dataFinal': fim,
          },
        );
        for (final item in resultado['data'] as List) {
          transacoes[item['id'] as String] = item;
        }
        if (resultado['meta']['hasNextPage'] != true) break;
      }
      if (!vigente()) return;
      final respostas = await Future.wait<Object>([
        lista('/contas'),
        objeto('/contas/saldos'),
        lista('/categorias'),
        objeto('/usuarios/me'),
      ]);
      if (!vigente()) return;
      final dados = <String, dynamic>{
        'inicio': inicio,
        'fim': fim,
        'transacoes': transacoes.values.toList(),
        'contas': respostas[0],
        'saldos': respostas[1],
        'categorias': respostas[2],
        'perfil': respostas[3],
      };
      mudou |=
          anterior == null ||
          dados.entries.any(
            (e) => jsonEncode(anterior[e.key]) != jsonEncode(e.value),
          );
      atualizadoEm = DateTime.now();
      await db.atualizar(chave, {
        ...dados,
        'atualizadoEm': atualizadoEm!.toIso8601String(),
      }, confirmados);
      disponivel = true;
    } catch (_) {
      if (vigente()) disponivel = false;
    } finally {
      if (vigente()) {
        try {
          if (escopo case final chave?) {
            final fila = await db.fila(chave);
            if (vigente()) _contar(fila);
          }
        } catch (_) {
          if (vigente()) disponivel = false;
        } finally {
          if (vigente()) {
            notifyListeners();
            if (mudou) sinal.avisar();
          }
        }
      }
    }
  }

  void _contar(List<Map<String, Object?>> fila) {
    pendentes = fila
        .where((i) => i['erro'] == null && i['confirmado'] == null)
        .length;
    rejeitados = fila.where((i) => i['erro'] != null).length;
  }

  Future<Json?> ler() async {
    final chave = escopo;
    if (chave == null) return null;
    final geracao = api.sessao.geracao;
    final dados = await local!.ler(chave);
    if (geracao != api.sessao.geracao) throw StateError('Sessão alterada.');
    return dados;
  }

  Future<List<Json>> lancamentosLocais() async {
    final chave = escopo;
    if (chave == null) return [];
    final geracao = api.sessao.geracao;
    final fila = await local!.fila(chave);
    if (geracao != api.sessao.geracao) throw StateError('Sessão alterada.');
    return fila.map((item) {
      final confirmado = item['confirmado'] as String?;
      if (confirmado != null) return jsonDecode(confirmado) as Json;
      return {
        ...jsonDecode(item['conteudo'] as String) as Json,
        'criadoEm': item['criado_em'],
        'atualizadoEm': item['criado_em'],
        'origem': 'MANUAL',
        'pendenteLocal': true,
        'erroSincronizacao': item['erro'],
      };
    }).toList();
  }

  Future<bool> enfileirar(Json dados, {String? substituir}) async {
    final chave = escopo;
    if (chave == null) return false;
    final geracao = api.sessao.geracao;
    await local!.enfileirar(chave, dados, substituir: substituir);
    if (geracao != api.sessao.geracao) throw StateError('Sessão alterada.');
    pendentes++;
    if (substituir != null) rejeitados--;
    notifyListeners();
    sinal.avisar();
    unawaited(atualizar(repetir: true));
    return true;
  }

  Future<void> descartarRejeitado(String id) async {
    final chave = escopo;
    final geracao = api.sessao.geracao;
    if (chave == null || !await local!.descartarRejeitado(chave, id)) {
      throw StateError('Lançamento indisponível para descarte.');
    }
    if (geracao != api.sessao.geracao) return;
    rejeitados--;
    notifyListeners();
    sinal.avisar();
  }

  @override
  void dispose() {
    _timer?.cancel();
    api.sessao.removeListener(_sessaoAlterada);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
