import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/erro_com_retry.dart';
import '../../core/widgets/folha.dart';
import '../../core/widgets/toast.dart';
import '../../../utils/formatadores.dart';
import '../lancamento_detalhe_viewmodel.dart';

class FolhaDetalheLancamento extends StatelessWidget {
  const FolhaDetalheLancamento({super.key});
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LancamentoDetalheViewModel>();
    final l = vm.item;
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhe do lançamento')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (vm.carregando) const Center(child: CircularProgressIndicator()),
            if (vm.erro != null)
              ErroComRetry(mensagem: vm.erro!, tentar: vm.carregar),
            if (l != null) ...[
              Text(
                l.descricao,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                l.valor.formatado,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Data'),
                subtitle: Text(
                  '${dataCurta(l.data)} · ${l.data.substring(0, 4)}',
                ),
              ),
              if (l.carteiraOrigemId != null)
                ListTile(
                  title: Text(l.transferencia ? 'De' : 'Carteira'),
                  subtitle: Text(vm.carteiraNome(l.carteiraOrigemId)),
                ),
              if (l.carteiraDestinoId != null)
                ListTile(
                  title: Text(l.transferencia ? 'Para' : 'Carteira'),
                  subtitle: Text(vm.carteiraNome(l.carteiraDestinoId)),
                ),
              if (!l.transferencia)
                ListTile(
                  title: const Text('Tipo'),
                  subtitle: Text(vm.tipoNome),
                ),
              const SizedBox(height: 16),
              if (l.pendenteLocal) ...[
                Text(l.erroSincronizacao ?? 'Pendente de sincronização'),
                if (l.erroSincronizacao != null) ...[
                  OutlinedButton(
                    onPressed: vm.salvando
                        ? null
                        : () async {
                            final salvo = await context.push<bool>(
                              '/lancamento/${l.id}/editar',
                            );
                            if (salvo == true && context.mounted) context.pop();
                          },
                    child: const Text('Ajustar lançamento'),
                  ),
                  TextButton(
                    onPressed: vm.salvando
                        ? null
                        : () async {
                            if (!await confirmar(
                              context,
                              'Descartar lançamento?',
                              'O lançamento será removido deste aparelho.',
                            ))
                              return;
                            if (await vm.descartarRejeitado() &&
                                context.mounted)
                              context.pop();
                          },
                    child: const Text('Descartar lançamento'),
                  ),
                ],
              ] else ...[
                OutlinedButton.icon(
                  onPressed: vm.salvando
                      ? null
                      : () async {
                          await context.push('/lancamento/${l.id}/editar');
                          if (context.mounted) vm.carregar();
                        },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Editar'),
                ),
                TextButton.icon(
                  onPressed: vm.salvando
                      ? null
                      : () async {
                          if (!await confirmar(
                            context,
                            'Excluir este lançamento?',
                            l.transferencia
                                ? 'O saldo das duas carteiras volta na hora.'
                                : 'O saldo da carteira volta na hora.',
                          ))
                            return;
                          if (await vm.excluir() && context.mounted) {
                            mostrarToast(
                              context,
                              'Lançamento excluído. Saldo atualizado.',
                            );
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/carteiras');
                            }
                          }
                        },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Excluir'),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
