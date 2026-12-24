import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../data/services/sincronizacao.dart';
import '../../routing/rotas.dart';
import '../../utils/formatadores.dart';
import '../lancamento/widgets/linha_lancamento.dart';
import '../../data/services/api/conversores.dart';

class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key, required this.shell});
  final StatefulNavigationShell shell;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    floatingActionButton: FloatingActionButton(
      tooltip: 'Novo lançamento',
      onPressed: () => context.push(Rotas.novoLancamento),
      child: const Icon(Icons.add),
    ),
    bottomNavigationBar: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _EstadoSincronizacao(),
        NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(Icons.account_balance_wallet),
              label: 'Carteiras',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Resultados',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
      ],
    ),
  );
}

class _EstadoSincronizacao extends StatelessWidget {
  const _EstadoSincronizacao();

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<Sincronizacao>();
    if (sync.local == null) return const SizedBox.shrink();
    final atualizado = sync.atualizadoEm;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                [
                  if (sync.disponivel == false) 'API indisponível',
                  if (atualizado != null)
                    'Dados e saldos de ${dataCurta(dataIso(atualizado))} '
                        'às ${TimeOfDay.fromDateTime(atualizado).format(context)}',
                ].join(' · '),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            if (sync.pendentes + sync.rejeitados > 0)
              TextButton(
                onPressed: () => _mostrarFila(context, sync),
                child: Text('${sync.pendentes + sync.rejeitados} na fila'),
              ),
            IconButton(
              tooltip: 'Sincronizar agora',
              onPressed: () => sync.atualizar(),
              icon: const Icon(Icons.sync),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _mostrarFila(BuildContext context, Sincronizacao sync) async {
    final itens = await sync.lancamentosLocais();
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      builder: (folha) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(16),
            children: itens.where((j) => j['pendenteLocal'] == true).map((j) {
              final item = lancamentoDeJson(j);
              return LinhaLancamento(
                lancamento: item,
                onTap: () {
                  Navigator.of(folha).pop();
                  context.push('/lancamento/${item.id}');
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
