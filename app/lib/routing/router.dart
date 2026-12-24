import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/services/sessao_storage.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/carteiras_repository.dart';
import '../data/repositories/lancamentos_repository.dart';
import '../data/repositories/perfil_repository.dart';
import '../data/repositories/resultados_repository.dart';
import '../data/repositories/tipos_repository.dart';
import '../data/repositories/tema_repository.dart';
import '../data/repositories/saldos_alterados.dart';
import '../data/services/preferencias_storage.dart';
import '../ui/auth/boas_vindas_screen.dart';
import '../ui/auth/auth_screen.dart';
import '../ui/auth/auth_viewmodel.dart';
import '../ui/carteiras/carteiras_screen.dart';
import '../ui/carteiras/carteiras_viewmodel.dart';
import '../ui/carteiras/carteira_form_screen.dart';
import '../ui/carteiras/carteira_form_viewmodel.dart';
import '../ui/carteiras/carteira_detalhe_screen.dart';
import '../ui/carteiras/carteira_detalhe_viewmodel.dart';
import '../ui/lancamento/lancamento_form_screen.dart';
import '../ui/lancamento/lancamento_form_viewmodel.dart';
import '../ui/lancamento/lancamento_detalhe_viewmodel.dart';
import '../ui/lancamento/widgets/folha_detalhe_lancamento.dart';
import '../ui/resultados/resultados_screen.dart';
import '../ui/resultados/resultados_viewmodel.dart';
import '../ui/perfil/perfil_screen.dart';
import '../ui/perfil/perfil_viewmodel.dart';
import '../ui/perfil/tipos_screen.dart';
import '../ui/perfil/tipos_viewmodel.dart';
import '../ui/shell/shell_screen.dart';
import '../ui/core/widgets/folha_page.dart';
import 'rotas.dart';

GoRouter criarRouter(SessaoStorage sessao) {
  final raiz = GlobalKey<NavigatorState>();
  Widget carteiraForm(BuildContext c, {String? id, bool primeira = false}) =>
      ChangeNotifierProvider(
        create: (_) =>
            CarteiraFormViewModel(c.read<CarteirasRepository>(), id: id),
        child: CarteiraFormScreen(primeira: primeira),
      );
  Widget lancamentoForm(BuildContext c, GoRouterState s, {String? id}) =>
      ChangeNotifierProvider(
        create: (_) => LancamentoFormViewModel(
          c.read<LancamentosRepository>(),
          c.read<CarteirasRepository>(),
          c.read<TiposRepository>(),
          c.read<PreferenciasStorage>(),
          id: id,
          modo: s.uri.queryParameters['modo'] ?? 'SAIDA',
          carteiraId: s.uri.queryParameters['carteira'],
        ),
        child: const LancamentoFormScreen(),
      );
  return GoRouter(
    navigatorKey: raiz,
    initialLocation: sessao.autenticada && sessao.primeiraCarteira
        ? Rotas.primeiraCarteira
        : Rotas.carteiras,
    refreshListenable: sessao,
    // Uma única proteção cobre links diretos e expiração da sessão.
    redirect: (context, state) {
      final publico = [
        Rotas.boasVindas,
        Rotas.login,
        Rotas.cadastro,
      ].contains(state.uri.path);
      if (!sessao.autenticada) return publico ? null : Rotas.boasVindas;
      if (publico)
        return sessao.primeiraCarteira
            ? Rotas.primeiraCarteira
            : Rotas.carteiras;
      return null;
    },
    errorBuilder: (c, s) => Scaffold(
      appBar: AppBar(title: const Text('Página não encontrada')),
      body: Center(
        child: TextButton(
          onPressed: () => c.go(Rotas.carteiras),
          child: const Text('Voltar para carteiras'),
        ),
      ),
    ),
    routes: [
      GoRoute(
        path: Rotas.boasVindas,
        builder: (c, s) => const BoasVindasScreen(),
      ),
      GoRoute(
        path: Rotas.login,
        builder: (c, s) => ChangeNotifierProvider(
          create: (_) => AuthViewModel(c.read<AuthRepository>()),
          child: const AuthScreen(),
        ),
      ),
      GoRoute(
        path: Rotas.cadastro,
        builder: (c, s) => ChangeNotifierProvider(
          create: (_) =>
              AuthViewModel(c.read<AuthRepository>(), cadastro: true),
          child: const AuthScreen(),
        ),
      ),
      GoRoute(
        path: Rotas.primeiraCarteira,
        builder: (c, s) => carteiraForm(c, primeira: true),
      ),
      StatefulShellRoute.indexedStack(
        builder: (c, s, shell) => KeyedSubtree(
          key: ValueKey(sessao.geracao),
          child: ShellScreen(shell: shell),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rotas.carteiras,
                builder: (c, s) => ChangeNotifierProvider(
                  create: (_) => CarteirasViewModel(
                    c.read<CarteirasRepository>(),
                    c.read<LancamentosRepository>(),
                    c.read<PerfilRepository>(),
                    c.read<SaldosAlterados>(),
                  ),
                  child: const CarteirasScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'nova',
                    parentNavigatorKey: raiz,
                    builder: (c, s) => carteiraForm(c),
                  ),
                  GoRoute(
                    path: ':id/editar',
                    parentNavigatorKey: raiz,
                    builder: (c, s) =>
                        carteiraForm(c, id: s.pathParameters['id']),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: raiz,
                    builder: (c, s) => ChangeNotifierProvider(
                      create: (_) => CarteiraDetalheViewModel(
                        s.pathParameters['id']!,
                        c.read<CarteirasRepository>(),
                        c.read<LancamentosRepository>(),
                        c.read<TiposRepository>(),
                        c.read<SaldosAlterados>(),
                      ),
                      child: const CarteiraDetalheScreen(),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rotas.resultados,
                builder: (c, s) => ChangeNotifierProvider(
                  create: (_) => ResultadosViewModel(
                    c.read<ResultadosRepository>(),
                    c.read<TiposRepository>(),
                    c.read<SaldosAlterados>(),
                  ),
                  child: const ResultadosScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rotas.perfil,
                builder: (c, s) => ChangeNotifierProvider(
                  create: (_) => PerfilViewModel(
                    c.read<PerfilRepository>(),
                    c.read<AuthRepository>(),
                    c.read<TemaRepository>(),
                    c.read<TiposRepository>(),
                    c.read<SaldosAlterados>(),
                  ),
                  child: const PerfilScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'tipos',
                    parentNavigatorKey: raiz,
                    builder: (c, s) => ChangeNotifierProvider(
                      create: (_) => TiposViewModel(c.read<TiposRepository>()),
                      child: const TiposScreen(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Rotas.novoLancamento,
        builder: (c, s) => lancamentoForm(c, s),
      ),
      GoRoute(
        path: '/transferencia',
        redirect: (c, s) => '/lancamento/novo?modo=TRANSFERENCIA',
      ),
      GoRoute(
        path: '/lancamento/:id/editar',
        builder: (c, s) => lancamentoForm(c, s, id: s.pathParameters['id']),
      ),
      GoRoute(
        path: '/lancamento/:id',
        pageBuilder: (c, s) => FolhaPage<void>(
          key: s.pageKey,
          child: ChangeNotifierProvider(
            create: (_) => LancamentoDetalheViewModel(
              s.pathParameters['id']!,
              c.read<LancamentosRepository>(),
              c.read<CarteirasRepository>(),
              c.read<TiposRepository>(),
            ),
            child: const FolhaDetalheLancamento(),
          ),
        ),
      ),
    ],
  );
}
