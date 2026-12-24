import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/tema/cores.dart';
import '../core/widgets/erro_com_retry.dart';
import '../core/widgets/estado_vazio.dart';
import '../lancamento/widgets/linha_lancamento.dart';
import '../../utils/formatadores.dart';
import 'carteira_detalhe_viewmodel.dart';

class CarteiraDetalheScreen extends StatelessWidget {
  const CarteiraDetalheScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CarteiraDetalheViewModel>();
    final c = vm.carteira;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: context.cores.navy,
        foregroundColor: context.cores.sobreNavy,
        title: Text(c?.nome ?? 'Carteira'),
        actions: [
          if (c != null)
            IconButton(
              tooltip: 'Editar carteira',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/carteiras/${c.id}/editar'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Novo lançamento',
        onPressed: () => context.push('/lancamento/novo?carteira=${vm.id}'),
        child: const Icon(Icons.add),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 300) vm.mais();
          return false;
        },
        child: RefreshIndicator(
          onRefresh: vm.atualizar,
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: vm.itens.length + 2,
            itemBuilder: (context, index) {
              if (index == 0)
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (c != null)
                      Container(
                        color: context.cores.navy,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Saldo confirmado',
                              style: TextStyle(color: context.cores.sobreNavy),
                            ),
                            Text(
                              c.saldo.formatado,
                              style: Theme.of(context).textTheme.headlineLarge
                                  ?.copyWith(
                                    color: c.saldo.centavos < 0
                                        ? context.cores.saida
                                        : context.cores.sobreNavy,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${c.tipoNome}${c.bancoNome == null ? (c.tipo == 'DINHEIRO' ? '' : ' · Sem banco') : ' · ${c.bancoNome}'}${c.incluirNoSaldoTotal ? '' : ' · Fora do total'}',
                              style: TextStyle(color: context.cores.sobreNavy),
                            ),
                          ],
                        ),
                      ),
                    if (vm.carregando) const LinearProgressIndicator(),
                    if (vm.erro != null)
                      ErroComRetry(mensagem: vm.erro!, tentar: vm.carregar),
                    if (!vm.carregando && vm.erro == null && vm.itens.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: EstadoVazio('Nenhum lançamento nesta carteira.'),
                      ),
                  ],
                );
              if (index == vm.itens.length + 1)
                return Column(
                  children: [
                    if (vm.carregandoMais) const CircularProgressIndicator(),
                    if (vm.erroPagina != null)
                      ErroComRetry(mensagem: vm.erroPagina!, tentar: vm.mais),
                    if (vm.temMais &&
                        !vm.carregandoMais &&
                        vm.erroPagina == null)
                      TextButton(
                        onPressed: vm.mais,
                        child: const Text('Carregar mais'),
                      ),
                  ],
                );
              final l = vm.itens[index - 1];
              final novoDia = index == 1 || vm.itens[index - 2].data != l.data;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (novoDia)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                        child: Text(
                          dataCurta(l.data),
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                    LinhaLancamento(
                      lancamento: l,
                      carteiraId: vm.id,
                      tipoNome: vm.nomeTipo(l.tipoId),
                      onTap: () => context.push('/lancamento/${l.id}'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
