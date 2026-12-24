import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/services/api_client.dart';
import '../data/services/dados_offline.dart';
import '../data/services/sincronizacao.dart';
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
  Dependencias._(
    this.sessao,
    this.preferencias,
    this.api,
    this.tema,
    this.sinal,
    this.sync,
  );
  final SessaoStorage sessao;
  final PreferenciasStorage preferencias;
  final ApiClient api;
  final TemaRepository tema;
  final SaldosAlterados sinal;
  final Sincronizacao sync;
  static Future<Dependencias> criar() async {
    final preferencias = PreferenciasStorage(
      await SharedPreferences.getInstance(),
    );
    final sessao = SessaoStorage(const FlutterSecureStorage());
    await sessao.restaurar();
    final api = ApiClient(sessao);
    final sinal = SaldosAlterados();
    final mobile =
        !kIsWeb &&
        [
          TargetPlatform.iOS,
          TargetPlatform.android,
        ].contains(defaultTargetPlatform);
    final local = mobile ? await DadosOffline.abrir() : null;
    final sync = Sincronizacao(api, local, sinal)..iniciar();
    return Dependencias._(
      sessao,
      preferencias,
      api,
      TemaRepository(preferencias),
      sinal,
      sync,
    );
  }

  List<SingleChildWidget> get providers => [
    ChangeNotifierProvider<SessaoStorage>.value(value: sessao),
    Provider<PreferenciasStorage>.value(value: preferencias),
    Provider<ApiClient>.value(value: api),
    ChangeNotifierProvider<TemaRepository>.value(value: tema),
    ChangeNotifierProvider.value(value: sinal),
    ChangeNotifierProvider.value(value: sync),
    Provider(create: (c) => AuthRepository(api, sessao, preferencias, sync)),
    Provider(create: (c) => PerfilRepository(api, sync)),
    Provider(create: (c) => CarteirasRepository(api, sinal, sync)),
    Provider(create: (c) => TiposRepository(api, sinal, sync)),
    Provider(create: (c) => LancamentosRepository(api, sinal, sync)),
    Provider(
      create: (c) => ResultadosRepository(c.read<LancamentosRepository>()),
    ),
  ];
}
