import 'package:flutter/material.dart';

class EstadoVazio extends StatelessWidget {
  const EstadoVazio(this.texto, {super.key, this.acao});
  final String texto;
  final Widget? acao;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(Icons.account_balance_wallet_outlined, size: 40),
          const SizedBox(height: 12),
          Text(texto, textAlign: TextAlign.center),
          if (acao != null) ...[const SizedBox(height: 12), acao!],
        ],
      ),
    ),
  );
}
