import 'package:flutter/material.dart';
import '../perfil_viewmodel.dart';
import '../../core/widgets/botao_primario.dart';

class FolhaPerfil extends StatefulWidget {
  const FolhaPerfil({super.key, required this.vm, required this.modo});
  final PerfilViewModel vm;
  final String modo;
  @override
  State<FolhaPerfil> createState() => _FolhaPerfilState();
}

class _FolhaPerfilState extends State<FolhaPerfil> {
  late String nome = widget.vm.usuario?.nome ?? '';
  final senha = TextEditingController();
  String nova = '';
  bool confirmou = false;
  @override
  void initState() {
    super.initState();
    if (widget.modo == 'excluir') senha.addListener(_atualizarConfirmacao);
  }

  void _atualizarConfirmacao() => setState(() {});

  @override
  void dispose() {
    senha.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final excluir = widget.modo == 'excluir';
    final alterar = widget.modo == 'senha';
    return ListenableBuilder(
      listenable: widget.vm,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            excluir
                ? 'Excluir minha conta'
                : alterar
                ? 'Alterar senha'
                : 'Editar perfil',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          if (excluir)
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text(
                'Sua conta e os dados das carteiras exclusivas serão apagados. Carteiras compartilhadas ficam com os demais membros. Digite sua senha para confirmar.',
              ),
            ),
          if (!excluir && !alterar)
            TextFormField(
              enabled: !widget.vm.salvando,
              initialValue: nome,
              maxLength: 100,
              onChanged: (v) => nome = v,
              decoration: const InputDecoration(labelText: 'Nome'),
            ),
          if (excluir || alterar)
            TextField(
              controller: senha,
              enabled: !widget.vm.salvando,
              obscureText: true,
              maxLength: 200,
              decoration: InputDecoration(
                labelText: alterar ? 'Senha atual' : 'Senha',
              ),
            ),
          if (alterar) ...[
            const SizedBox(height: 16),
            TextField(
              enabled: !widget.vm.salvando,
              obscureText: true,
              maxLength: 200,
              onChanged: (v) => nova = v,
              decoration: const InputDecoration(
                labelText: 'Nova senha',
                helperText: 'No mínimo 8 caracteres.',
              ),
            ),
          ],
          if (excluir)
            CheckboxListTile(
              value: confirmou,
              onChanged: widget.vm.salvando
                  ? null
                  : (v) => setState(() => confirmou = v ?? false),
              title: const Text(
                'Entendo que a exclusão da minha conta é definitiva.',
              ),
            ),
          if (widget.vm.erroFormulario != null)
            Text(
              widget.vm.erroFormulario!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 16),
          BotaoPrimario(
            texto: excluir ? 'Excluir minha conta' : 'Salvar alterações',
            ocupado: widget.vm.salvando,
            onPressed: excluir && (!confirmou || senha.text.isEmpty)
                ? null
                : () async {
                    void fecharFolha() {
                      if (context.mounted &&
                          ModalRoute.of(context)?.isCurrent == true) {
                        Navigator.pop(context);
                      }
                    }

                    if (excluir) {
                      await widget.vm.excluir(
                        senha.text,
                        aoConfirmar: fecharFolha,
                      );
                      return;
                    }
                    final ok = alterar
                        ? await widget.vm.alterarSenha(senha.text, nova)
                        : await widget.vm.salvarNome(nome);
                    if (ok) fecharFolha();
                  },
          ),
        ],
      ),
    );
  }
}
