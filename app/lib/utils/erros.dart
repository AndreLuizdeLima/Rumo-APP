import 'package:dio/dio.dart';

class Falha {
  const Falha(
    this.mensagem, {
    this.status,
    this.conflito = false,
    this.historicoNaoSincronizado = false,
  });
  final String mensagem;
  final int? status;
  final bool conflito, historicoNaoSincronizado;
}

class HistoricoNaoSincronizado implements Exception {
  const HistoricoNaoSincronizado();
}

Falha traduzirErro(Object erro) {
  if (erro is HistoricoNaoSincronizado) {
    return const Falha(
      'Este período ainda precisa ser consultado com internet.',
      historicoNaoSincronizado: true,
    );
  }
  if (erro is DioException) {
    final status = erro.response?.statusCode;
    if ([
      DioExceptionType.connectionTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.connectionError,
    ].contains(erro.type)) {
      return const Falha('Sem conexão. Verifique a internet e tente de novo.');
    }
    if (status == 429)
      return const Falha(
        'Muitas tentativas. Aguarde um minuto e tente de novo.',
        status: 429,
      );
    if (status == 401)
      return const Falha('E-mail ou senha inválidos.', status: 401);
    final body = erro.response?.data;
    final mensagem = body is Map ? body['message'] : null;
    String texto = mensagem is List
        ? mensagem.join('\n')
        : mensagem is String
        ? mensagem
        : 'Não foi possível concluir. Tente de novo.';
    texto = texto
        .replaceAll('Categoria', 'Tipo')
        .replaceAll('categoria', 'tipo')
        .replaceAll('Conta', 'Carteira')
        .replaceAll('conta', 'carteira')
        .replaceAll('Transação', 'Lançamento')
        .replaceAll('transação', 'lançamento');
    final conflito =
        status == 412 ||
        (status == 409 && body is Map && body.containsKey('atual'));
    if (conflito)
      texto = 'Este item mudou em outro lugar. Recarregamos para você.';
    return Falha(texto, status: status, conflito: conflito);
  }
  if (erro is FormatException)
    return const Falha('Os dados recebidos são inválidos. Tente de novo.');
  return const Falha('Não foi possível concluir. Tente de novo.');
}
