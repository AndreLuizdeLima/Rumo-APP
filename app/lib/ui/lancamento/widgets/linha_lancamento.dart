import 'package:flutter/material.dart';
import '../../core/tema/cores.dart';
import '../../../domain/models/lancamento.dart';
import '../../../utils/formatadores.dart';

class LinhaLancamento extends StatelessWidget {
  const LinhaLancamento({
    super.key,
    required this.lancamento,
    required this.onTap,
    this.carteiraId,
    this.tipoNome,
  });
  final Lancamento lancamento;
  final String? carteiraId, tipoNome;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final l = lancamento;
    final cor = l.transferencia
        ? Theme.of(context).colorScheme.onSurface
        : l.saidaDe(carteiraId)
        ? context.cores.saida
        : context.cores.entrada;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: Icon(
          l.transferencia
              ? Icons.swap_horiz
              : l.saidaDe(carteiraId)
              ? Icons.arrow_upward
              : Icons.arrow_downward,
          color: cor,
        ),
        title: Text(l.descricao),
        subtitle: Text(
          '${tipoNome ?? (l.transferencia
                  ? 'Transferência'
                  : l.inicial
                  ? 'Saldo inicial'
                  : l.tipo == 'SAIDA'
                  ? 'Saída'
                  : 'Entrada')} · ${dataCurta(l.data)}${l.erroSincronizacao != null
              ? ' · Precisa de ajuste'
              : l.pendenteLocal
              ? ' · Pendente de sincronização'
              : ''}',
        ),
        trailing: Text(
          '${l.transferencia && carteiraId == null
              ? ''
              : l.saidaDe(carteiraId)
              ? '−'
              : '+'}${l.valor.formatado}',
          style: TextStyle(color: cor, fontWeight: FontWeight.w700),
        ),
        onTap: onTap,
      ),
    );
  }
}
