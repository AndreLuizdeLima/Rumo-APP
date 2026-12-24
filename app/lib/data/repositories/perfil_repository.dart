import '../../domain/models/usuario.dart';
import '../../utils/result.dart';
import '../services/api_client.dart';
import '../services/sincronizacao.dart';
import '../services/api/conversores.dart';

class PerfilRepository {
  PerfilRepository(this.api, this.sync);
  final ApiClient api;
  final Sincronizacao sync;
  Future<Result<Usuario>> carregar() => tentar(() async {
    final dados = await sync.ler();
    return usuarioDeJson(
      dados?['perfil'] as Map<String, dynamic>? ??
          (await api.dio.get<Map<String, dynamic>>('/usuarios/me')).data!,
    );
  });
  Future<Result<Usuario>> salvar(String nome) => tentar(() async {
    final resposta = await api.dio.patch<Map<String, dynamic>>(
      '/usuarios/me',
      data: {'nome': nome.trim()},
    );
    await sync.atualizar(repetir: true);
    return usuarioDeJson(resposta.data!);
  });
  Future<Result<void>> alterarSenha(String atual, String nova) =>
      tentar(() async {
        await api.dio.post<dynamic>(
          '/usuarios/me/senha',
          data: {'senhaAtual': atual, 'novaSenha': nova},
        );
      });
  Future<Result<void>> excluir(String senha) => tentar(() async {
    final resposta = await api.dio.delete<dynamic>(
      '/usuarios/me',
      data: {'senha': senha},
    );
    if (resposta.statusCode != 204) {
      throw const FormatException('A API não confirmou a exclusão.');
    }
  });
}
