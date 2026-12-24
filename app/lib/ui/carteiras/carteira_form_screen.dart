import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/widgets/botao_primario.dart';
import '../core/widgets/campo_valor.dart';
import '../core/widgets/erro_com_retry.dart';
import '../core/widgets/folha.dart';
import '../core/widgets/toast.dart';
import 'carteira_form_viewmodel.dart';
import 'widgets/folha_banco.dart';

class CarteiraFormScreen extends StatelessWidget {
  const CarteiraFormScreen({super.key, this.primeira = false});
  final bool primeira;
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CarteiraFormViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          primeira
              ? 'Crie sua primeira carteira'
              : vm.id == null
              ? 'Nova carteira'
              : 'Editar carteira',
        ),
      ),
      body: vm.carregando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: AbsorbPointer(
                absorbing: vm.salvando,
                child: Column(
                  key: ValueKey(vm.revisao),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (primeira)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 20),
                        child: Text(
                          'Carteira é onde o dinheiro está: uma conta no banco, a poupança ou o dinheiro vivo.',
                        ),
                      ),
                    if (vm.erro != null)
                      ErroComRetry(
                        mensagem: vm.erro!,
                        tentar: vm.id == null ? vm.salvar : vm.carregar,
                      ),
                    TextFormField(
                      initialValue: vm.nome,
                      onChanged: (v) => vm.nome = v,
                      maxLength: 100,
                      decoration: InputDecoration(
                        labelText: 'Nome da carteira',
                        hintText: 'Ex.: Nubank, Reserva, Carteira',
                        errorText: vm.campos['nome'],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          (const {
                                'CORRENTE': 'Corrente',
                                'POUPANCA': 'Poupança',
                                'DINHEIRO': 'Dinheiro',
                                'INVESTIMENTO': 'Investimento',
                              }).entries
                              .map(
                                (e) => ChoiceChip(
                                  label: Text(e.value),
                                  selected: vm.tipo == e.key,
                                  onSelected: (_) => vm.alterarTipo(e.key),
                                ),
                              )
                              .toList(),
                    ),
                    const SizedBox(height: 16),
                    if (vm.tipo != 'DINHEIRO') ...[
                      ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                        leading: const Icon(Icons.account_balance_outlined),
                        title: const Text('Banco (opcional)'),
                        subtitle: Text(vm.bancoNome ?? 'Sem banco'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => abrirFolha<void>(
                          context,
                          FolhaBanco(selecionar: vm.banco),
                        ),
                      ),
                      if (vm.campos['banco'] != null) Text(vm.campos['banco']!),
                      const SizedBox(height: 16),
                    ],
                    if (vm.id == null)
                      CampoValor(
                        rotulo: 'Saldo atual',
                        formatarCentavos: true,
                        inicial: vm.saldo,
                        onChanged: (v) => vm.saldo = v,
                        erro: vm.campos['saldo'],
                      )
                    else
                      const Text(
                        'O saldo inicial não muda aqui. Para corrigir, edite o lançamento “Saldo inicial” na carteira.',
                      ),
                    const SizedBox(height: 16),
                    const Text('Cor'),
                    Wrap(
                      spacing: 8,
                      children:
                          [
                                '#7C3AED',
                                '#2563EB',
                                '#65A30D',
                                '#F59E0B',
                                '#DC2626',
                                '#0891B2',
                              ]
                              .map(
                                (c) => Semantics(
                                  label: 'Cor $c',
                                  selected: vm.cor == c,
                                  button: true,
                                  child: IconButton(
                                    tooltip: 'Cor $c',
                                    style: IconButton.styleFrom(
                                      backgroundColor: Color(
                                        int.parse(
                                          c.replaceFirst('#', 'FF'),
                                          radix: 16,
                                        ),
                                      ),
                                    ),
                                    onPressed: () => vm.mudarCor(c),
                                    icon: Icon(
                                      vm.cor == c ? Icons.check : null,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.surface,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Somar no total'),
                      subtitle: const Text(
                        'Desligue para uma carteira que não quer ver no saldo geral.',
                      ),
                      value: vm.incluir,
                      onChanged: vm.mudarInclusao,
                    ),
                    const SizedBox(height: 16),
                    BotaoPrimario(
                      texto: vm.id == null
                          ? 'Criar carteira'
                          : 'Salvar alterações',
                      ocupado: vm.salvando,
                      onPressed: () async {
                        if (await vm.salvar() && context.mounted) {
                          if (vm.id == null)
                            mostrarToast(context, 'Carteira criada');
                          context.go('/carteiras');
                        }
                      },
                    ),
                    if (primeira)
                      TextButton(
                        onPressed: () => context.go('/carteiras'),
                        child: const Text(
                          'Agora não, usar a carteira Dinheiro',
                        ),
                      ),
                    if (vm.anterior != null)
                      TextButton(
                        onPressed: () async {
                          final arquivar = vm.emUso;
                          if (!await confirmar(
                            context,
                            arquivar
                                ? 'Arquivar carteira?'
                                : 'Excluir carteira?',
                            arquivar
                                ? 'O histórico será preservado. A carteira sairá da lista.'
                                : 'Se houver lançamentos, a carteira poderá ser arquivada.',
                            acao: arquivar ? 'Arquivar' : 'Excluir',
                          ))
                            return;
                          if (await vm.remover(arquivar: arquivar) &&
                              context.mounted)
                            context.go('/carteiras');
                        },
                        child: Text(
                          vm.emUso ? 'Arquivar carteira' : 'Excluir carteira',
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
