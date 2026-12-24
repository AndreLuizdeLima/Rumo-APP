import 'package:flutter/foundation.dart';
import '../../utils/result.dart';
import '../../utils/erros.dart';

abstract class ViewModel extends ChangeNotifier {
  bool carregando = false, salvando = false;
  String? erro;
  Map<String, String> campos = {};
  bool _descartada = false;
  bool get descartada => _descartada;
  int revisao = 0;
  void avisar() {
    if (!_descartada) notifyListeners();
  }

  void falhar(Falha falha) {
    erro = falha.mensagem;
  }

  Future<bool> executar(
    Future<Result<void>> Function() acao, {
    void Function(Falha)? aoFalhar,
  }) async {
    if (salvando) return false;
    salvando = true;
    erro = null;
    avisar();
    try {
      final result = await acao();
      if (_descartada) return false;
      if (result case Erro(:final falha)) {
        (aoFalhar ?? falhar)(falha);
        return false;
      }
      return true;
    } finally {
      salvando = false;
      avisar();
    }
  }

  @override
  void dispose() {
    _descartada = true;
    super.dispose();
  }
}
