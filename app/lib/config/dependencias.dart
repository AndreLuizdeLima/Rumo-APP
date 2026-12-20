import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/services/api_client.dart';
import '../data/services/sessao_storage.dart';
import '../data/services/preferencias_storage.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/carteiras_repository.dart';
import '../data/repositories/tipos_repository.dart';
import '../data/repositories/lancamentos_repository.dart';
import '../data/repositories/resultados_repository.dart';
import '../data/repositories/perfil_repository.dart';
import '../data/repositories/tema_repository.dart';
import '../data/repositories/saldos_alterados.dart';
class Dependencias {
  Dependencias._(this.sessao,this.preferencias,this.api,this.tema);
  final SessaoStorage sessao;
  final PreferenciasStorage preferencias;
  final ApiClient api;
  final TemaRepository tema;
  static Future<Dependencias> criar() async {
    final preferencias=PreferenciasStorage(await SharedPreferences.getInstance());
    final sessao=SessaoStorage(const FlutterSecureStorage());
    await sessao.restaurar();
    return Dependencias._(sessao,preferencias,ApiClient(sessao),TemaRepository(preferencias));
  }
  List<SingleChildWidget> get providers => [
    ChangeNotifierProvider<SessaoStorage>.value(value:sessao),
    Provider<PreferenciasStorage>.value(value:preferencias),
    Provider<ApiClient>.value(value:api),
    ChangeNotifierProvider<TemaRepository>.value(value:tema),
    ChangeNotifierProvider(create:(_) => SaldosAlterados()),
    Provider(create:(c) => AuthRepository(api,sessao,preferencias)),
    Provider(create:(c) => PerfilRepository(api)),
    Provider(create:(c) => CarteirasRepository(api,c.read<SaldosAlterados>())),
    Provider(create:(c) => TiposRepository(api,c.read<SaldosAlterados>())),
    Provider(create:(c) => LancamentosRepository(api,c.read<SaldosAlterados>())),
    Provider(create:(c) => ResultadosRepository(c.read<LancamentosRepository>())),
  ];
}
