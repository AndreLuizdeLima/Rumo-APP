import 'package:flutter/material.dart';

import '../lancamento_form_viewmodel.dart';

class FolhaEscolherTipo extends StatefulWidget {
  const FolhaEscolherTipo({super.key, required this.vm});

  final LancamentoFormViewModel vm;

  @override
  State<FolhaEscolherTipo> createState() => _FolhaEscolherTipoState();
}

class _FolhaEscolherTipoState extends State<FolhaEscolherTipo> {
  String busca = '';

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final tipos = vm.buscarTiposCompativeis(busca);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Escolher tipo', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        TextField(
          decoration: const InputDecoration(
            labelText: 'Buscar tipo',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (valor) => setState(() => busca = valor),
        ),
        ListTile(
          leading: const Icon(Icons.add),
          title: const Text('Criar novo tipo'),
          onTap: () => Navigator.pop(context, true),
        ),
        if (tipos.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('Nenhum tipo encontrado.'),
          ),
        for (final tipo in tipos)
          ListTile(
            title: Text(tipo.nome),
            selected: vm.tipoId == tipo.id,
            trailing: vm.tipoId == tipo.id ? const Icon(Icons.check) : null,
            onTap: () {
              vm.selecionarTipo(tipo.id);
              Navigator.pop(context, false);
            },
          ),
      ],
    );
  }
}
