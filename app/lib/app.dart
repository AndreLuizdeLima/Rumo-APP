import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'data/services/sessao_storage.dart';
import 'data/repositories/tema_repository.dart';
import 'routing/router.dart';
import 'ui/core/tema/tema_claro.dart';
import 'ui/core/tema/tema_escuro.dart';

class RumoApp extends StatelessWidget {
  const RumoApp({super.key});
  @override
  Widget build(BuildContext context) =>
      _AppComSessao(key: ValueKey(context.watch<SessaoStorage>().geracao));
}

class _AppComSessao extends StatefulWidget {
  const _AppComSessao({super.key});
  @override
  State<_AppComSessao> createState() => _RumoAppState();
}

class _RumoAppState extends State<_AppComSessao> {
  GoRouter? _router;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _router ??= criarRouter(context.read<SessaoStorage>());
  }

  @override
  void dispose() {
    _router?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Rumo',
    debugShowCheckedModeBanner: false,
    theme: temaClaro(),
    darkTheme: temaEscuro(),
    themeMode: context.watch<TemaRepository>().modo,
    locale: const Locale('pt', 'BR'),
    supportedLocales: const [Locale('pt', 'BR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    routerConfig: _router,
  );
}
