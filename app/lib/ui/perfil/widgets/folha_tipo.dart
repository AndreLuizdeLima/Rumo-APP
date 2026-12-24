import 'package:flutter/material.dart';
import '../../../domain/models/tipo.dart';
import '../../core/widgets/botao_primario.dart';
import '../../core/widgets/folha.dart';
import '../tipos_viewmodel.dart';

class FolhaTipo extends StatefulWidget {
  const FolhaTipo({super.key, required this.vm, this.tipo});
  final TiposViewModel vm;
  final Tipo? tipo;
  @override
  State<FolhaTipo> createState() => _FolhaTipoState();
}

class _FolhaTipoState extends State<FolhaTipo> {
  late String nome = widget.tipo?.nome ?? '';
  late String sentido = widget.tipo?.sentido ?? 'DESPESA';
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.vm,
    builder: (context, _) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.tipo == null ? 'Novo tipo' : 'Editar tipo',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        if (widget.tipo == null) ...[
          LayoutBuilder(
            builder: (context, constraints) => DropdownMenu<String>(
              width: constraints.maxWidth,
              menuStyle: MenuStyle(
                maximumSize: WidgetStatePropertyAll(
                  Size(constraints.maxWidth, double.infinity),
                ),
              ),
              inputDecorationTheme: Theme.of(context).inputDecorationTheme,
              label: const Text('Categoria'),
              initialSelection: sentido,
              enabled: !widget.vm.salvando,
              enableSearch: false,
              requestFocusOnTap: false,
              dropdownMenuEntries: const [
                DropdownMenuEntry(value: 'DESPESA', label: 'Despesa'),
                DropdownMenuEntry(value: 'RECEITA', label: 'Receita'),
              ],
              onSelected: (valor) {
                if (valor != null) setState(() => sentido = valor);
              },
            ),
          ),
          const SizedBox(height: 16),
        ],
        TextFormField(
          initialValue: nome,
          enabled: !widget.vm.salvando,
          maxLength: 60,
          onChanged: (v) => nome = v,
          decoration: InputDecoration(
            labelText: 'Nome',
            errorText: widget.vm.erroFormulario,
          ),
        ),
        const SizedBox(height: 16),
        BotaoPrimario(
          texto: widget.tipo == null ? 'Criar tipo' : 'Salvar alterações',
          ocupado: widget.vm.salvando,
          onPressed: () async {
            final atual = widget.tipo == null
                ? null
                : widget.vm.tipos
                      .where((t) => t.id == widget.tipo!.id)
                      .firstOrNull;
            if (widget.tipo != null && atual == null) return;
            if (await widget.vm.salvar(nome, sentido, anterior: atual) &&
                context.mounted)
              Navigator.pop(context);
          },
        ),
        if (widget.tipo != null)
          TextButton(
            onPressed: widget.vm.salvando
                ? null
                : () async {
                    final arquivar = widget.vm.emUso;
                    if (!await confirmar(
                      context,
                      arquivar ? 'Arquivar tipo?' : 'Excluir tipo?',
                      arquivar
                          ? 'O tipo some da escolha, mas o histórico continua.'
                          : 'Se houver lançamentos, o tipo poderá ser arquivado.',
                      acao: arquivar ? 'Arquivar' : 'Excluir',
                    ))
                      return;
                    final atual = widget.vm.tipos
                        .where((t) => t.id == widget.tipo!.id)
                        .firstOrNull;
                    if (atual == null) return;
                    if (await widget.vm.remover(atual, arquivar: arquivar) &&
                        context.mounted)
                      Navigator.pop(context);
                  },
            child: Text(widget.vm.emUso ? 'Arquivar tipo' : 'Excluir tipo'),
          ),
      ],
    ),
  );
}
