import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../domain/models/preferencia_tema.dart';
import '../core/widgets/erro_com_retry.dart';
import '../core/widgets/folha.dart';
import 'perfil_viewmodel.dart';
import 'widgets/folha_perfil.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PerfilViewModel>();
    final u = vm.usuario;
    void editar(String modo) {
      vm.iniciarFormulario();
      abrirFolha<void>(
        context,
        FolhaPerfil(vm: vm, modo: modo),
        usarNavegadorRaiz: modo == 'excluir',
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: RefreshIndicator(
        onRefresh: vm.atualizar,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
          children: [
            if (vm.carregando) const LinearProgressIndicator(),
            if (vm.erro != null)
              ErroComRetry(mensagem: vm.erro!, tentar: vm.carregar),
            if (u != null)
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(child: Text(u.iniciais)),
                  title: Text(u.nome),
                  subtitle: Text(u.email),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: vm.salvando ? null : () => editar('nome'),
                ),
              ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.sell_outlined),
                title: const Text('Tipos de despesa e receita'),
                subtitle: Text('${vm.quantidadeTipos} tipos · criar novos'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/perfil/tipos'),
              ),
            ),
            const SizedBox(height: 20),
            Text('Aparência', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: PreferenciaTema.values.map((preferencia) {
                  final icone = switch (preferencia) {
                    PreferenciaTema.claro => Icons.light_mode_outlined,
                    PreferenciaTema.escuro => Icons.dark_mode_outlined,
                    PreferenciaTema.sistema =>
                      Icons.settings_brightness_outlined,
                  };
                  return ChoiceChip(
                    avatar: Icon(icone, size: 18),
                    label: Text(preferencia.rotulo),
                    selected: vm.aparencia == preferencia,
                    showCheckmark: false,
                    onSelected: vm.salvando
                        ? null
                        : (_) => vm.mudarTema(preferencia),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.lock_outline),
                    title: const Text('Alterar senha'),
                    onTap: vm.salvando ? null : () => editar('senha'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text('Sair'),
                    onTap: vm.salvando ? null : vm.sair,
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.delete_outline,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    title: Text(
                      'Excluir minha conta',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    onTap: vm.salvando ? null : () => editar('excluir'),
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
