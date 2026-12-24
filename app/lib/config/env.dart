abstract final class Env {
  static const apiUrl = String.fromEnvironment('API_URL');
  static void conferir() {
    final uri = Uri.tryParse(apiUrl);
    if (uri == null ||
        !uri.hasAuthority ||
        !['http', 'https'].contains(uri.scheme)) {
      throw StateError(
        'Informe API_URL com --dart-define-from-file=env/dev.json.',
      );
    }
    const producao = bool.fromEnvironment('dart.vm.product');
    if (producao && uri.scheme != 'https') {
      throw StateError('A API de produção deve usar HTTPS.');
    }
  }
}
