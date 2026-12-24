import 'package:dio/dio.dart';
import '../../config/env.dart';
import 'sessao_storage.dart';

class ApiClient {
  ApiClient(this.sessao) {
    dio = Dio(
      BaseOptions(
        baseUrl: Env.apiUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (opcoes, handler) {
          final geracaoEsperada = opcoes.extra['geracaoEsperada'];
          if (geracaoEsperada != null && geracaoEsperada != sessao.geracao) {
            handler.reject(
              DioException.requestCancelled(
                requestOptions: opcoes,
                reason: 'Sessão alterada.',
              ),
            );
            return;
          }
          if (!opcoes.path.startsWith('/auth/') &&
              opcoes.extra['bootstrap'] != true) {
            if (sessao.accessToken != null)
              opcoes.headers['Authorization'] = 'Bearer ${sessao.accessToken}';
            if (sessao.carteiraId != null)
              opcoes.headers['X-Carteira-Id'] = sessao.carteiraId;
            opcoes.extra['geracaoSessao'] = sessao.geracao;
          }
          handler.next(opcoes);
        },
        onError: (erro, handler) async {
          final req = erro.requestOptions;
          if (erro.response?.statusCode != 401 ||
              req.path.startsWith('/auth/') ||
              req.extra['repetida'] == true ||
              req.extra['bootstrap'] == true ||
              req.extra['geracaoSessao'] != sessao.geracao ||
              !sessao.autenticada) {
            handler.next(erro);
            return;
          }
          final geracao = sessao.geracao;
          try {
            // Requisições concorrentes compartilham uma única renovação.
            if (req.headers['Authorization'] ==
                'Bearer ${sessao.accessToken}') {
              await (_renovacao ??= _renovar(
                geracao,
              ).whenComplete(() => _renovacao = null));
            }
            if (geracao != sessao.geracao || !sessao.autenticada) {
              handler.next(erro);
              return;
            }
            req.extra['repetida'] = true;
            req.headers['Authorization'] = 'Bearer ${sessao.accessToken}';
            handler.resolve(await dio.fetch<dynamic>(req));
          } on DioException catch (falha) {
            if (geracao == sessao.geracao &&
                falha.response?.statusCode == 401) {
              await sessao.limpar(expirou: true);
            }
            handler.next(falha);
          } catch (_) {
            handler.next(erro);
          }
        },
      ),
    );
  }
  final SessaoStorage sessao;
  late final Dio dio;
  Future<void>? _renovacao;
  Future<void> _renovar(int geracao) async {
    final resposta = await dio.post<Map<String, dynamic>>(
      '/auth/refresh',
      data: {'refreshToken': sessao.refreshToken},
    );
    await sessao.renovar(resposta.data!['accessToken'] as String, geracao);
  }

  Options versao(String atualizadoEm) =>
      Options(headers: {'If-Unmodified-Since': atualizadoEm});
}
