import 'package:flutter/material.dart';
import '../lancamento_form_viewmodel.dart';
import '../../core/widgets/botao_primario.dart';

class FolhaNovoTipo extends StatelessWidget {
  const FolhaNovoTipo({super.key, required this.vm});
  final LancamentoFormViewModel vm;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: vm,
    builder: (context, _) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Novo tipo de ${vm.modo == 'SAIDA' ? 'despesa' : 'receita'}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        TextFormField(
          autofocus: true,
          enabled: !vm.criandoTipo,
          maxLength: 60,
          initialValue: vm.nomeNovoTipo,
          onChanged: (valor) => vm.nomeNovoTipo = valor,
          decoration: InputDecoration(
            labelText: 'Nome',
            hintText: 'Ex.: Gasolina',
            errorText: vm.erroTipo,
          ),
        ),
        const SizedBox(height: 16),
        BotaoPrimario(
          texto: 'Criar tipo',
          ocupado: vm.criandoTipo,
          onPressed: () async {
            if (await vm.novoTipo(vm.nomeNovoTipo) && context.mounted)
              Navigator.pop(context);
          },
        ),
      ],
    ),
  );
}
