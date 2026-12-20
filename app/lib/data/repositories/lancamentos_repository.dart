import '../../domain/models/lancamento.dart';
import '../../domain/models/pagina_lancamentos.dart';
import '../../utils/result.dart';
import '../services/api_client.dart';
import '../services/api/conversores.dart';
import 'saldos_alterados.dart';
class LancamentosRepository {
  LancamentosRepository(this.api, this.sinal);
  final ApiClient api;
  final SaldosAlterados sinal;
  Future<Result<PaginaLancamentos>> listar({String? carteiraId, int pagina = 1, int limite = 20, String? inicio, String? fim}) => tentar(() async {
    final j = (await api.dio.get<Map<String,dynamic>>('/transacoes',queryParameters:{'page':pagina,'limit':limite,if(carteiraId != null)'contaId':carteiraId,if(inicio != null)'dataInicial':inicio,if(fim != null)'dataFinal':fim})).data!;
    return PaginaLancamentos((j['data'] as List<dynamic>).map((l) => lancamentoDeJson(l as Map<String,dynamic>)).toList(), (j['meta'] as Map)['hasNextPage'] == true);
  });
  Future<Result<Lancamento>> buscar(String id) => tentar(() async => lancamentoDeJson((await api.dio.get<Map<String,dynamic>>('/transacoes/$id')).data!));
  Future<Result<void>> salvar(Map<String,dynamic> dados, {Lancamento? anterior}) => tentar(() async {
    if (anterior == null) { await api.dio.post<dynamic>('/transacoes',data:dados); }
    else { await api.dio.patch<dynamic>('/transacoes/${anterior.id}',data:dados,options:api.versao(anterior.atualizadoEm)); }
    sinal.avisar();
  });
  Future<Result<void>> excluir(String id) => tentar(() async { await api.dio.delete<dynamic>('/transacoes/$id'); sinal.avisar(); });
}
