import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
class SessaoStorage extends ChangeNotifier {
  SessaoStorage(this._storage);
  final FlutterSecureStorage _storage;
  String? accessToken, refreshToken, carteiraId;
  String? aviso;
  int geracao = 0;
  bool primeiraCarteira = false;
  Future<void> _gravacoes = Future<void>.value();
  Future<void> _gravar(Future<void> Function() acao) {
    final proxima = _gravacoes.then((_) => acao());
    _gravacoes = proxima.catchError((Object _) {});
    return proxima;
  }
  bool get autenticada => accessToken != null && carteiraId != null;
  Future<void> restaurar() async {
    final texto = await _storage.read(key:'sessao');
    if (texto == null) return;
    try {
      final j = jsonDecode(texto) as Map<String,dynamic>;
      accessToken = j['accessToken'] as String?; refreshToken = j['refreshToken'] as String?; carteiraId = j['carteiraId'] as String?;
      if (!autenticada || refreshToken == null) await limpar();
    } catch (_) { await limpar(); }
  }
  Future<void> salvar({required String access, required String refresh, required String carteira}) async {
    final versao = ++geracao;
    await _gravar(() async {
      if (versao != geracao) return;
      await _storage.write(key:'sessao', value:jsonEncode({'accessToken':access,'refreshToken':refresh,'carteiraId':carteira}));
    });
    if (versao != geracao) return;
    accessToken = access; refreshToken = refresh; carteiraId = carteira; aviso = null;
    notifyListeners();
  }
  Future<void> renovar(String access, int versao) async {
    await _gravar(() async {
      if (geracao != versao || !autenticada) return;
      await _storage.write(key:'sessao',value:jsonEncode({'accessToken':access,'refreshToken':refreshToken,'carteiraId':carteiraId}));
      if (geracao == versao) accessToken = access;
    });
  }
  Future<void> limpar({bool expirou = false, bool contaExcluida = false}) async {
    geracao++; accessToken = null; refreshToken = null; carteiraId = null; primeiraCarteira = false;
    aviso = contaExcluida ? 'Sua conta foi excluída.' : expirou ? 'Sua sessão expirou. Entre de novo.' : null;
    notifyListeners();
    await _gravar(() => _storage.delete(key:'sessao'));
  }
}
