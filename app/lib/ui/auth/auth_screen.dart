import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/widgets/botao_primario.dart';
import 'auth_viewmodel.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    Future<void> enviar() async {
      if (await vm.enviar() && context.mounted)
        context.go(vm.cadastro ? '/cadastro/primeira-carteira' : '/carteiras');
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(vm.cadastro ? 'Criar conta' : 'Entrar'),
        leading: IconButton(
          tooltip: 'Voltar',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/boas-vindas'),
        ),
      ),
      body: AutofillGroup(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (vm.cadastro) ...[
                TextFormField(
                  enabled: !vm.salvando,
                  initialValue: vm.nome,
                  onChanged: (v) => vm.nome = v,
                  autofillHints: const [AutofillHints.name],
                  textCapitalization: TextCapitalization.words,
                  maxLength: 100,
                  decoration: InputDecoration(
                    labelText: 'Nome',
                    hintText: 'Como quer ser chamado',
                    errorText: vm.campos['nome'],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                enabled: !vm.salvando,
                initialValue: vm.email,
                onChanged: (v) => vm.email = v,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  labelText: 'E-mail',
                  errorText: vm.campos['email'],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                enabled: !vm.salvando,
                initialValue: vm.senha,
                onChanged: (v) => vm.senha = v,
                obscureText: true,
                autofillHints: [
                  vm.cadastro
                      ? AutofillHints.newPassword
                      : AutofillHints.password,
                ],
                maxLength: 200,
                onFieldSubmitted: (_) => enviar(),
                decoration: InputDecoration(
                  labelText: 'Senha',
                  helperText: vm.cadastro ? 'No mínimo 8 caracteres.' : null,
                  errorText: vm.campos['senha'],
                ),
              ),
              const SizedBox(height: 16),
              if (vm.erro != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    vm.erro!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (vm.emailCadastrado)
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Entrar'),
                ),
              BotaoPrimario(
                texto: vm.cadastro ? 'Criar conta' : 'Entrar',
                ocupado: vm.salvando,
                onPressed: enviar,
              ),
              TextButton(
                onPressed: vm.salvando
                    ? null
                    : () => context.go(vm.cadastro ? '/login' : '/cadastro'),
                child: Text(vm.cadastro ? 'Já tenho conta' : 'Criar conta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
