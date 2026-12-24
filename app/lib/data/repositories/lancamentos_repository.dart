import 'package:dio/dio.dart';

import '../../domain/models/dinheiro.dart';
import '../../domain/models/lancamento.dart';
import '../../domain/models/pagina_lancamentos.dart';
import '../../utils/result.dart';
import '../../utils/erros.dart';
import '../services/api_client.dart';
import '../services/api/conversores.dart';
import '../services/dados_offline.dart';
import '../services/sincronizacao.dart';
import 'saldos_alterados.dart';

enum SituacaoSalvamento { confirmado, pendente }

class LancamentosRepository {
  LancamentosRepository(this.api, this.sinal, this.sync);
  final ApiClient api;
  final SaldosAlterados sinal;
  final Sincronizacao sync;

  Future<Result<PaginaLancamentos>> listar({
    String? carteiraId,
    int pagina = 1,
    int limite = 20,
    String? inicio,
    String? fim,
  }) => tentar(() async {
    final dados = await sync.ler();
    final locais = await sync.lancamentosLocais();

    bool noFiltro(Json item) {
      final data = item['data'] as String;
      return (inicio == null || data.compareTo(inicio) >= 0) &&
          (fim == null || data.compareTo(fim) <= 0) &&
          (carteiraId == null ||
              item['contaOrigemId'] == carteiraId ||
              item['contaDestinoId'] == carteiraId);
    }

    final fila = locais.where(noFiltro);
    final inicioLocal = dados?['inicio'] as String?;
    final fimLocal = dados?['fim'] as String?;
    final cobrePeriodo =
        inicio != null &&
        inicioLocal != null &&
        fimLocal != null &&
        inicio.compareTo(inicioLocal) >= 0 &&
        inicio.compareTo(fimLocal) <= 0;
    final confirmados = _ordenar(
      (dados?['transacoes'] as List? ?? []).cast<Json>().where(noFiltro),
    );
    final fimPagina = pagina * limite;
    if (dados != null &&
        (cobrePeriodo ||
            (inicio == null &&
                (sync.disponivel != true ||
                    confirmados.length >= fimPagina)))) {
      final itens = _ordenar([
        ...confirmados.skip((pagina - 1) * limite).take(limite),
        if (pagina == 1) ...fila,
      ]);
      return PaginaLancamentos(
        itens.map(lancamentoDeJson).toList(),
        confirmados.length > fimPagina ||
            (!cobrePeriodo &&
                sync.disponivel == true &&
                confirmados.length == fimPagina),
      );
    }
    if (dados != null && sync.disponivel == false && !cobrePeriodo) {
      throw const HistoricoNaoSincronizado();
    }

    final resposta = (await api.dio.get<Json>(
      '/transacoes',
      queryParameters: {
        'page': pagina,
        'limit': limite,
        if (carteiraId != null) 'contaId': carteiraId,
        if (inicio != null) 'dataInicial': inicio,
        if (fim != null) 'dataFinal': fim,
      },
    )).data!;
    final itens = _ordenar([
      ...(resposta['data'] as List).cast<Json>(),
      if (pagina == 1) ...fila,
    ]);
    return PaginaLancamentos(
      itens.map(lancamentoDeJson).toList(),
      resposta['meta']['hasNextPage'] == true,
    );
  });

  Future<Result<Dinheiro?>> saldoPendente(Set<String> contas) => tentar(
    () async {
      final locais = await sync.lancamentosLocais();
      Dinheiro? total;
      for (final item in locais) {
        if (item['pendenteLocal'] != true || item['erroSincronizacao'] != null)
          continue;
        final entrada = contas.contains(item['contaDestinoId']);
        final saida = contas.contains(item['contaOrigemId']);
        if (!entrada && !saida) continue;
        final valor = Dinheiro.decimal(item['valor'] as String);
        total = entrada
            ? (total ?? Dinheiro.zero) + valor
            : (total ?? Dinheiro.zero) - valor;
      }
      return total;
    },
  );

  List<Json> _ordenar(Iterable<Json> itens) {
    final unicos = <String, Json>{
      for (final item in itens) item['id'] as String: item,
    };
    return unicos.values.toList()..sort((a, b) {
      final data = (b['data'] as String).compareTo(a['data'] as String);
      if (data != 0) return data;
      final criacao = (b['criadoEm'] as String? ?? '').compareTo(
        a['criadoEm'] as String? ?? '',
      );
      return criacao != 0
          ? criacao
          : (b['id'] as String).compareTo(a['id'] as String);
    });
  }

  Future<Result<Lancamento>> buscar(String id) => tentar(() async {
    final locais = await sync.lancamentosLocais();
    final dados = await sync.ler();
    final item = [
      ...locais,
      ...(dados?['transacoes'] as List? ?? []).cast<Json>(),
    ].where((item) => item['id'] == id).firstOrNull;
    return lancamentoDeJson(
      item ?? (await api.dio.get<Json>('/transacoes/$id')).data!,
    );
  });

  Future<Result<SituacaoSalvamento>> salvar(
    Json dados, {
    Lancamento? anterior,
  }) => tentar(() async {
    if (anterior?.erroSincronizacao != null) {
      if (await sync.enfileirar(dados, substituir: anterior!.id)) {
        return SituacaoSalvamento.pendente;
      }
      throw StateError('Sessão indisponível.');
    }
    if (anterior == null &&
        ['ENTRADA', 'SAIDA'].contains(dados['tipo']) &&
        await sync.enfileirar(dados)) {
      return SituacaoSalvamento.pendente;
    }
    if (anterior?.pendenteLocal == true)
      throw StateError('Lançamento pendente.');
    if (anterior == null) {
      await api.dio.post<dynamic>('/transacoes', data: dados);
    } else {
      try {
        await api.dio.patch<dynamic>(
          '/transacoes/${anterior.id}',
          data: dados,
          options: api.versao(anterior.atualizadoEm),
        );
      } on DioException catch (erro) {
        if ([409, 412].contains(erro.response?.statusCode))
          await sync.atualizar();
        rethrow;
      }
    }
    await _atualizar();
    return SituacaoSalvamento.confirmado;
  });

  Future<Result<void>> excluir(String id) => tentar(() async {
    await api.dio.delete<dynamic>('/transacoes/$id');
    await _atualizar();
  });

  Future<Result<void>> descartarRejeitado(String id) =>
      tentar(() => sync.descartarRejeitado(id));

  Future<void> _atualizar() async {
    if (sync.local != null) {
      await sync.atualizar(repetir: true);
    } else {
      sinal.avisar();
    }
  }
}
