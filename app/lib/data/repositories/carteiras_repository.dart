import 'dart:async';
import '../../domain/models/carteira.dart';
import '../../utils/result.dart';
import '../services/api_client.dart';
import '../services/sincronizacao.dart';
import '../services/api/conversores.dart';
import 'saldos_alterados.dart';

class CarteirasRepository {
  CarteirasRepository(this.api, this.sinal, this.sync);
  final ApiClient api;
  final Sincronizacao sync;
  final SaldosAlterados sinal;
  Future<Result<List<Carteira>>> listar() => tentar(() async {
    final dados = await sync.ler();
    final List<dynamic> contas;
    final Map<String, dynamic> respostaSaldos;
    if (dados != null) {
      contas = dados['contas'] as List;
      respostaSaldos = dados['saldos'] as Map<String, dynamic>;
    } else {
      final respostas = await Future.wait([
        api.dio.get<List<dynamic>>('/contas'),
        api.dio.get<Map<String, dynamic>>('/contas/saldos'),
      ]);
      contas = respostas[0].data as List;
      respostaSaldos = respostas[1].data as Map<String, dynamic>;
    }
    final linhas = respostaSaldos['contas'] as List;
    final saldos = {
      for (final linha in linhas)
        linha['contaId'] as String: linha['saldo'] as String,
    };
    return contas
        .map(
          (j) => carteiraDeJson(
            j as Map<String, dynamic>,
            saldo: saldos[j['id']] ?? '0',
          ),
        )
        .toList();
  });
  Future<Result<Carteira>> buscar(String id) => tentar(() async {
    final dados = await sync.ler();
    final item = (dados?['contas'] as List?)
        ?.where((c) => c['id'] == id)
        .firstOrNull;
    return carteiraDeJson(
      item as Map<String, dynamic>? ??
          (await api.dio.get<Map<String, dynamic>>('/contas/$id')).data!,
    );
  });
  Future<Result<void>> salvar(
    Map<String, dynamic> dados, {
    Carteira? anterior,
  }) => tentar(() async {
    if (anterior == null) {
      await api.dio.post<dynamic>('/contas', data: dados);
    } else {
      await api.dio.patch<dynamic>(
        '/contas/${anterior.id}',
        data: dados,
        options: api.versao(anterior.atualizadoEm),
      );
    }
    if (sync.local != null) {
      unawaited(sync.atualizar(repetir: true));
    } else {
      sinal.avisar();
    }
  });
  Future<Result<void>> remover(Carteira carteira, {bool arquivar = false}) =>
      tentar(() async {
        if (arquivar) {
          await api.dio.patch<dynamic>(
            '/contas/${carteira.id}',
            data: {'arquivada': true},
            options: api.versao(carteira.atualizadoEm),
          );
        } else {
          await api.dio.delete<dynamic>('/contas/${carteira.id}');
        }
        if (sync.local != null) {
          unawaited(sync.atualizar(repetir: true));
        } else {
          sinal.avisar();
        }
      });
}
