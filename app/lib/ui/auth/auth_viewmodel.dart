import '../../data/repositories/auth_repository.dart';
import '../../utils/result.dart';
import '../../utils/erros.dart';
import '../core/viewmodel.dart';

class AuthViewModel extends ViewModel {
  AuthViewModel(this.auth, {this.cadastro = false});
  final AuthRepository auth;
  final bool cadastro;
  String nome = '', email = '', senha = '';
  bool emailCadastrado = false;
  Future<bool> enviar() async {
    if (salvando) return false;
    campos = {};
    erro = null;
    emailCadastrado = false;
    if (cadastro && (nome.trim().isEmpty || nome.trim().length > 100))
      campos['nome'] = 'Informe seu nome (até 100 caracteres).';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.trim()))
      campos['email'] = 'Informe um e-mail válido.';
    if (senha.isEmpty || senha.length > 200 || (cadastro && senha.length < 8))
      campos['senha'] = cadastro
          ? 'Use no mínimo 8 caracteres.'
          : 'Informe sua senha.';
    avisar();
    if (campos.isNotEmpty) return false;
    return executar(() async {
      final result = await auth.entrar(
        email,
        senha,
        nome: cadastro ? nome : null,
      );
      if (result case Erro(:final falha)) {
        emailCadastrado = cadastro && falha.status == 409;
        return Erro<void>(
          emailCadastrado
              ? const Falha('Este e-mail já está cadastrado.', status: 409)
              : falha,
        );
      }
      return const Ok<void>(null);
    });
  }
}
