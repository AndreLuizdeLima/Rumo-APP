import 'package:flutter/material.dart';

class BotaoPrimario extends StatelessWidget {
  const BotaoPrimario({
    super.key,
    required this.texto,
    required this.onPressed,
    this.ocupado = false,
  });
  final String texto;
  final VoidCallback? onPressed;
  final bool ocupado;
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: ocupado ? null : onPressed,
    child: ocupado
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(texto),
  );
}
