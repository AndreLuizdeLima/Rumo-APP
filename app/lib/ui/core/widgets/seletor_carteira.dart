import 'package:flutter/material.dart';

import '../../../domain/models/carteira.dart';

class SeletorCarteira extends StatelessWidget {
  const SeletorCarteira({
    super.key,
    required this.rotulo,
    required this.carteiras,
    required this.valor,
    required this.onChanged,
    this.excluir,
    this.erro,
    this.enabled = true,
  });

  final String rotulo;
  final List<Carteira> carteiras;
  final String? valor, excluir, erro;
  final ValueChanged<String?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final opcoes = carteiras.where((carteira) => carteira.id != excluir);
    final selecionada = opcoes
        .where((carteira) => carteira.id == valor)
        .firstOrNull;

    return LayoutBuilder(
      builder: (context, constraints) => DropdownMenu<String>(
        key: ValueKey((rotulo, selecionada?.id, selecionada?.nome)),
        width: constraints.maxWidth,
        menuStyle: MenuStyle(
          maximumSize: WidgetStatePropertyAll(
            Size(constraints.maxWidth, double.infinity),
          ),
        ),
        inputDecorationTheme: Theme.of(context).inputDecorationTheme,
        label: Text(rotulo),
        errorText: erro,
        initialSelection: selecionada?.id,
        enabled: enabled && opcoes.isNotEmpty,
        enableSearch: false,
        requestFocusOnTap: false,
        dropdownMenuEntries: [
          for (final carteira in opcoes)
            DropdownMenuEntry(
              value: carteira.id,
              label: carteira.nome,
              labelWidget: Text(carteira.nome, overflow: TextOverflow.ellipsis),
            ),
        ],
        onSelected: onChanged,
      ),
    );
  }
}
