import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../utils/formatadores.dart';
import '../core/widgets/botao_primario.dart';
import '../core/widgets/campo_valor.dart';
import '../core/widgets/erro_com_retry.dart';
import '../core/widgets/estado_vazio.dart';
import '../core/widgets/seletor_carteira.dart';
import '../core/widgets/folha.dart';
import '../core/widgets/toast.dart';
import 'lancamento_form_viewmodel.dart';
import 'widgets/folha_novo_tipo.dart';
import 'widgets/folha_escolher_tipo.dart';

class LancamentoFormScreen extends StatelessWidget {
  const LancamentoFormScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LancamentoFormViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text(vm.id == null ? 'Novo lançamento' : 'Editar lançamento'),
      ),
      body: vm.carregando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (vm.erro != null)
                    ErroComRetry(
                      mensagem: vm.erro!,
                      tentar: vm.dadosProntos ? vm.salvar : vm.carregar,
                    ),
                  if (vm.dadosProntos)
                    AbsorbPointer(
                      absorbing: vm.salvando || vm.criandoTipo,
                      child: Column(
                        key: ValueKey(vm.revisao),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (vm.id == null)
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children:
                                  (const {
                                        'SAIDA': 'Saída',
                                        'ENTRADA': 'Entrada',
                                        'TRANSFERENCIA': 'Transferência',
                                      }).entries
                                      .map(
                                        (e) => ChoiceChip(
                                          label: Text(e.value),
                                          selected: vm.modo == e.key,
                                          onSelected: (_) =>
                                              vm.mudarModo(e.key),
                                        ),
                                      )
                                      .toList(),
                            ),
                          const SizedBox(height: 24),
                          CampoValor(
                            inicial: vm.valor,
                            onChanged: (v) => vm.valor = v,
                            erro: vm.campos['valor'],
                            grande: true,
                            formatarCentavos: true,
                          ),
                          const SizedBox(height: 16),
                          if (vm.carteirasSelecionaveis.isEmpty ||
                              (vm.transferencia &&
                                  vm.carteirasSelecionaveis.length < 2))
                            EstadoVazio(
                              vm.transferencia
                                  ? 'Você precisa de duas carteiras para transferir.'
                                  : 'Crie uma carteira para lançar.',
                              acao: TextButton(
                                onPressed: () async {
                                  await context.push('/carteiras/nova');
                                  if (context.mounted) vm.carregar();
                                },
                                child: const Text('Criar outra carteira'),
                              ),
                            ),
                          if (vm.modo != 'ENTRADA') ...[
                            SeletorCarteira(
                              rotulo: vm.transferencia
                                  ? 'De qual carteira'
                                  : 'Carteira',
                              carteiras: vm.carteirasSelecionaveis,
                              valor: vm.origemId,
                              onChanged: vm.selecionarOrigem,
                              erro: vm.campos['origem'],
                            ),
                            const SizedBox(height: 16),
                          ],
                          if (vm.modo != 'SAIDA') ...[
                            SeletorCarteira(
                              rotulo: vm.transferencia
                                  ? 'Para qual carteira'
                                  : 'Carteira',
                              carteiras: vm.carteirasSelecionaveis,
                              valor: vm.destinoId,
                              excluir: vm.transferencia ? vm.origemId : null,
                              onChanged: vm.selecionarDestino,
                              erro: vm.campos['destino'],
                            ),
                            const SizedBox(height: 16),
                          ],
                          if (vm.exigeTipo) ...[
                            Text(
                              'Tipo de ${vm.modo == 'SAIDA' ? 'despesa' : 'receita'}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ...vm.tiposCompativeis
                                    .where(
                                      (t) =>
                                          vm.tiposCompativeis.indexOf(t) < 5 ||
                                          t.id == vm.tipoId,
                                    )
                                    .map(
                                      (t) => ChoiceChip(
                                        label: Text(t.nome),
                                        selected: vm.tipoId == t.id,
                                        onSelected: (_) =>
                                            vm.selecionarTipo(t.id),
                                      ),
                                    ),
                                ActionChip(
                                  label: const Text('Mais…'),
                                  onPressed: () async {
                                    final novo = await abrirFolha<bool>(
                                      context,
                                      FolhaEscolherTipo(vm: vm),
                                    );
                                    if (novo == true && context.mounted) {
                                      vm.prepararNovoTipo();
                                      abrirFolha<void>(
                                        context,
                                        FolhaNovoTipo(vm: vm),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                            if (vm.campos['tipo'] != null)
                              Text(
                                vm.campos['tipo']!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            const SizedBox(height: 16),
                          ],
                          TextFormField(
                            initialValue: vm.descricao,
                            onChanged: (v) => vm.descricao = v,
                            maxLength: 255,
                            decoration: InputDecoration(
                              labelText: 'Descrição',
                              hintText: vm.transferencia
                                  ? 'Opcional'
                                  : 'Ex.: Mercado, Gasolina',
                              errorText: vm.campos['descricao'],
                            ),
                          ),
                          const SizedBox(height: 16),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.calendar_today_outlined),
                            title: const Text('Data'),
                            subtitle: Text(
                              '${dataCurta(dataIso(vm.data))} · ${vm.data.year}',
                            ),
                            trailing: const Icon(Icons.edit_calendar_outlined),
                            onTap: () async {
                              final hoje = hojeSaoPaulo();
                              final data = await showDatePicker(
                                context: context,
                                initialDate: vm.data.isAfter(hoje)
                                    ? hoje
                                    : vm.data,
                                firstDate: DateTime(1900),
                                lastDate: hoje,
                                locale: const Locale('pt', 'BR'),
                              );
                              if (data != null) vm.selecionarData(data);
                            },
                          ),
                          if (vm.campos['data'] != null)
                            Text(vm.campos['data']!),
                          const SizedBox(height: 24),
                          BotaoPrimario(
                            texto: vm.id != null
                                ? 'Salvar alterações'
                                : vm.transferencia
                                ? 'Transferir'
                                : vm.modo == 'SAIDA'
                                ? 'Lançar saída'
                                : 'Lançar entrada',
                            ocupado: vm.salvando,
                            onPressed:
                                vm.transferencia &&
                                    vm.carteirasSelecionaveis.length < 2
                                ? null
                                : () async {
                                    if (await vm.salvar() && context.mounted) {
                                      mostrarToast(
                                        context,
                                        vm.mensagemSucesso ??
                                            'Lançamento salvo.',
                                      );
                                      if (context.canPop()) {
                                        context.pop(true);
                                      } else {
                                        context.go('/carteiras');
                                      }
                                    }
                                  },
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
