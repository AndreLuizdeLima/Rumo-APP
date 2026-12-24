import 'package:dio/dio.dart';
import '../../domain/models/usuario.dart';
import '../../utils/result.dart';
import '../services/api_client.dart';
import '../services/sincronizacao.dart';
import '../services/sessao_storage.dart';
import '../services/preferencias_storage.dart';
import '../services/api/conversores.dart';

class AuthRepository {
  AuthRepository(this.api, this.sessao, this.preferencias, this.sync);
  final ApiClient api;
  final Sincronizacao sync;
  final SessaoStorage sessao;
  final PreferenciasStorage preferencias;
  Usuario? usuario;
  Future<Result<Usuario>> entrar(String email, String senha, {String? nome}) =>
      tentar(() async {
        final resposta = await api.dio.post<Map<String, dynamic>>(
          nome == null ? '/auth/login' : '/auth/cadastro',
          data: {
            'email': email.trim(),
            'password': senha,
            if (nome != null) 'nome': nome.trim(),
          },
        );
        final tokens = resposta.data!;
        final opcoes = Options(
          headers: {'Authorization': 'Bearer ${tokens['accessToken']}'},
          extra: {'bootstrap': true},
        );
        final carteiras = (await api.dio.get<List<dynamic>>(
          '/carteiras',
          options: opcoes,
        )).data!;
        if (carteiras.isEmpty)
          throw const FormatException('Carteira não encontrada.');
        final perfil = usuarioDeJson(
          (await api.dio.get<Map<String, dynamic>>(
            '/usuarios/me',
            options: opcoes,
          )).data!,
        );
        await preferencias.limparUsuario();
        usuario = perfil;
        sessao.primeiraCarteira = nome != null;
        await sessao.salvar(
          access: tokens['accessToken'] as String,
          refresh: tokens['refreshToken'] as String,
          carteira: (carteiras.first as Map)['id'] as String,
          usuario: perfil.id,
        );
        return perfil;
      });
  Future<Result<void>> sair({bool contaExcluida = false}) => tentar(() async {
    final id = sessao.usuarioId;
    usuario = null;
    await sessao.limpar(contaExcluida: contaExcluida);
    if (contaExcluida && id != null) await sync.local?.excluirUsuario(id);
    await preferencias.limparUsuario();
  });
}
