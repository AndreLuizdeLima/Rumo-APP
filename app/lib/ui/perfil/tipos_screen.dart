import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/widgets/erro_com_retry.dart';
import '../core/widgets/estado_vazio.dart';
import '../core/widgets/folha.dart';
import 'tipos_viewmodel.dart';
import 'widgets/folha_tipo.dart';

class TiposScreen extends StatelessWidget {
  const TiposScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TiposViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Tipos de despesa e receita')),
      body: RefreshIndicator(
        onRefresh: vm.atualizar,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Tipos agrupam os lançamentos, como Mercado, Gasolina ou Salário. Toque em um tipo para renomear ou remover.',
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                vm.iniciarFormulario();
                abrirFolha<void>(context, FolhaTipo(vm: vm));
              },
              icon: const Icon(Icons.add),
              label: const Text('Novo tipo'),
            ),
            if (vm.carregando) const LinearProgressIndicator(),
            if (vm.erro != null)
              ErroComRetry(mensagem: vm.erro!, tentar: vm.carregar),
            for (final sentido in ['DESPESA', 'RECEITA']) ...[
              const SizedBox(height: 20),
              Text(
                sentido == 'DESPESA' ? 'Despesas' : 'Receitas',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (!vm.carregando && vm.erro == null && vm.de(sentido).isEmpty)
                const EstadoVazio('Nenhum tipo ainda.'),
              ...vm
                  .de(sentido)
                  .map(
                    (t) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.sell_outlined),
                        title: Text(t.nome),
                        trailing: const Icon(Icons.edit_outlined),
                        onTap: () {
                          vm.iniciarFormulario();
                          abrirFolha<void>(context, FolhaTipo(vm: vm, tipo: t));
                        },
                      ),
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
  }
}
