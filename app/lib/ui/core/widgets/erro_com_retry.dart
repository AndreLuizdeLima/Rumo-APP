import 'package:flutter/material.dart';

class ErroComRetry extends StatelessWidget {
  const ErroComRetry({super.key, required this.mensagem, required this.tentar});
  final String mensagem;
  final VoidCallback tentar;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          mensagem,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        TextButton(onPressed: tentar, child: const Text('Tentar de novo')),
      ],
    ),
  );
}
