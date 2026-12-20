import '../../domain/models/usuario.dart';
import '../../utils/result.dart';
import '../services/api_client.dart';
import '../services/api/conversores.dart';
class PerfilRepository {
  PerfilRepository(this.api);
  final ApiClient api;
  Future<Result<Usuario>> carregar() => tentar(() async => usuarioDeJson((await api.dio.get<Map<String,dynamic>>('/usuarios/me')).data!));
  Future<Result<Usuario>> salvar(String nome) => tentar(() async => usuarioDeJson((await api.dio.patch<Map<String,dynamic>>('/usuarios/me',data:{'nome':nome.trim()})).data!));
  Future<Result<void>> alterarSenha(String atual, String nova) => tentar(() async { await api.dio.post<dynamic>('/usuarios/me/senha',data:{'senhaAtual':atual,'novaSenha':nova}); });
  Future<Result<void>> excluir(String senha) => tentar(() async { final resposta = await api.dio.delete<dynamic>('/usuarios/me', data: {'senha': senha});
    if (resposta.statusCode != 204) {
      throw const FormatException('A API não confirmou a exclusão.');
    } });
}
