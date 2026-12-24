import 'dart:async';
import '../../domain/models/tipo.dart';
import '../../utils/result.dart';
import '../services/api_client.dart';
import '../services/sincronizacao.dart';
import '../services/api/conversores.dart';
import 'saldos_alterados.dart';

class TiposRepository {
  TiposRepository(this.api, this.sinal, this.sync);
  final ApiClient api;
  final Sincronizacao sync;
  final SaldosAlterados sinal;
  Future<Result<List<Tipo>>> listar() => tentar(() async {
    final dados = await sync.ler();
    final lista =
        dados?['categorias'] as List? ??
        (await api.dio.get<List<dynamic>>('/categorias')).data!;
    return lista.map((j) => tipoDeJson(j as Map<String, dynamic>)).toList();
  });
  Future<Result<Tipo>> salvar(Map<String, dynamic> dados, {Tipo? anterior}) =>
      tentar(() async {
        final resposta = anterior == null
            ? await api.dio.post<Map<String, dynamic>>(
                '/categorias',
                data: dados,
              )
            : await api.dio.patch<Map<String, dynamic>>(
                '/categorias/${anterior.id}',
                data: dados,
                options: api.versao(anterior.atualizadoEm),
              );
        if (sync.local != null) {
          unawaited(sync.atualizar(repetir: true));
        } else {
          sinal.avisar();
        }
        return tipoDeJson(resposta.data!);
      });
  Future<Result<void>> remover(Tipo tipo, {bool arquivar = false}) =>
      tentar(() async {
        if (arquivar) {
          await api.dio.patch<dynamic>(
            '/categorias/${tipo.id}',
            data: {'arquivada': true},
            options: api.versao(tipo.atualizadoEm),
          );
        } else {
          await api.dio.delete<dynamic>('/categorias/${tipo.id}');
        }
        if (sync.local != null) {
          unawaited(sync.atualizar(repetir: true));
        } else {
          sinal.avisar();
        }
      });
}
