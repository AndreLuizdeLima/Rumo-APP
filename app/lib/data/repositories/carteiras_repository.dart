import '../../domain/models/carteira.dart';
import '../../utils/result.dart';
import '../services/api_client.dart';
import '../services/api/conversores.dart';
import 'saldos_alterados.dart';
class CarteirasRepository {
  CarteirasRepository(this.api, this.sinal);
  final ApiClient api;
  final SaldosAlterados sinal;
  Future<Result<List<Carteira>>> listar() => tentar(() async {
    final respostas = await Future.wait<dynamic>([api.dio.get<List<dynamic>>('/contas'),api.dio.get<Map<String,dynamic>>('/contas/saldos')]);
    final linhas = (respostas[1].data as Map<String,dynamic>)['contas'] as List<dynamic>;
    final saldos = {for(final linha in linhas) (linha as Map)['contaId'] as String:linha['saldo'] as String};
    return (respostas[0].data as List<dynamic>).map((j) => carteiraDeJson(j as Map<String,dynamic>,saldo:saldos[j['id']] ?? '0')).toList();
  });
  Future<Result<Carteira>> buscar(String id) => tentar(() async => carteiraDeJson((await api.dio.get<Map<String,dynamic>>('/contas/$id')).data!));
  Future<Result<void>> salvar(Map<String,dynamic> dados, {Carteira? anterior}) => tentar(() async {
    if (anterior == null) { await api.dio.post<dynamic>('/contas',data:dados); }
    else { await api.dio.patch<dynamic>('/contas/${anterior.id}',data:dados,options:api.versao(anterior.atualizadoEm)); }
    sinal.avisar();
  });
  Future<Result<void>> remover(Carteira carteira, {bool arquivar = false}) => tentar(() async {
    if (arquivar) { await api.dio.patch<dynamic>('/contas/${carteira.id}',data:{'arquivada':true},options:api.versao(carteira.atualizadoEm)); }
    else { await api.dio.delete<dynamic>('/contas/${carteira.id}'); }
    sinal.avisar();
  });
}
