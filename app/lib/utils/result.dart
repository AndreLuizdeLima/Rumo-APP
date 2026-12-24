import 'erros.dart';

sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.valor);
  final T valor;
}

final class Erro<T> extends Result<T> {
  const Erro(this.falha);
  final Falha falha;
}

Future<Result<T>> tentar<T>(Future<T> Function() operacao) async {
  try {
    return Ok(await operacao());
  } catch (erro) {
    return Erro(traduzirErro(erro));
  }
}
