import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/tema/cores.dart';
import '../core/widgets/erro_com_retry.dart';
import '../core/widgets/estado_vazio.dart';
import '../lancamento/widgets/linha_lancamento.dart';
import 'carteiras_viewmodel.dart';

class CarteirasScreen extends StatelessWidget {
  const CarteirasScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CarteirasViewModel>();
    final cores = context.cores;
    return RefreshIndicator(
      onRefresh: vm.atualizar,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
            color: cores.navy,
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Olá, ${vm.usuario?.nome.split(' ').first ?? ''}',
                          style: TextStyle(color: cores.sobreNavy),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Perfil',
                        onPressed: () => context.go('/perfil'),
                        icon: Icon(
                          Icons.person_outline,
                          color: cores.sobreNavy,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Saldo total confirmado',
                    style: TextStyle(color: cores.sobreNavy),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    vm.saldoDisponivel ? vm.total.formatado : '—',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: vm.total.centavos < 0
                          ? cores.saida
                          : cores.sobreNavy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (vm.variacaoPendente case final valor?)
                    Text(
                      'Variação pendente ${valor.centavos > 0 ? '+' : ''}${valor.formatado}',
                      style: TextStyle(color: cores.sobreNavy),
                    ),
                ],
              ),
            ),
          ),
          if (vm.carregando) const LinearProgressIndicator(),
          if (vm.erro != null)
            ErroComRetry(mensagem: vm.erro!, tentar: vm.carregar),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!vm.carregando && vm.erro == null && vm.carteiras.isEmpty)
                  const EstadoVazio('Nenhuma carteira ainda.'),
                ...vm.carteiras.map(
                  (c) => Card(
                    child: ListTile(
                      minVerticalPadding: 16,
                      leading: CircleAvatar(
                        backgroundColor: c.cor == null
                            ? cores.amber
                            : Color(
                                int.parse(
                                  c.cor!.replaceFirst('#', 'FF'),
                                  radix: 16,
                                ),
                              ),
                        foregroundColor: cores.sobreNavy,
                        child: const Icon(
                          Icons.account_balance_wallet_outlined,
                        ),
                      ),
                      title: Text(c.nome),
                      subtitle: Text(
                        '${c.tipoNome}${c.bancoNome == null ? '' : ' · ${c.bancoNome}'}${c.incluirNoSaldoTotal ? '' : ' · fora do total'}',
                      ),
                      trailing: Text(
                        c.saldo.formatado,
                        style: TextStyle(
                          color: c.saldo.centavos < 0 ? cores.saida : null,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () => context.push('/carteiras/${c.id}'),
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push('/carteiras/nova'),
                  icon: const Icon(Icons.add),
                  label: const Text('Nova carteira'),
                ),
                const SizedBox(height: 24),
                Text(
                  'Últimos lançamentos',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (!vm.carregando && vm.erro == null && vm.recentes.isEmpty)
                  const EstadoVazio(
                    'Toque no + para lançar a primeira despesa.',
                  ),
                ...vm.recentes.map(
                  (l) => LinhaLancamento(
                    lancamento: l,
                    onTap: () => context.push('/lancamento/${l.id}'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
