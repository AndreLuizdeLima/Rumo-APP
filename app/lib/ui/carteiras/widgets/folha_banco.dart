import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'folha_banco_viewmodel.dart';

class FolhaBanco extends StatelessWidget {
  const FolhaBanco({super.key, required this.selecionar});
  final void Function(String? codigo, String? nome) selecionar;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => FolhaBancoViewModel(),
    child: Consumer<FolhaBancoViewModel>(
      builder: (context, vm, _) {
        void escolher(String? codigo, String? nome) {
          selecionar(codigo, nome);
          Navigator.pop(context);
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Banco', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              autofocus: true,
              maxLength: 100,
              onChanged: vm.pesquisar,
              decoration: const InputDecoration(
                labelText: 'Buscar banco ou código',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            ListTile(
              title: const Text('Sem banco'),
              onTap: () => escolher(null, null),
            ),
            ...vm.filtrados.map(
              (b) => ListTile(
                leading: Text(b.$1),
                title: Text(b.$2),
                onTap: () => escolher(b.$1, b.$2),
              ),
            ),
            if (vm.busca.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.add),
                title: Text('Usar “${vm.busca}” como nome do banco'),
                onTap: () => escolher(null, vm.busca),
              ),
          ],
        );
      },
    ),
  );
}
