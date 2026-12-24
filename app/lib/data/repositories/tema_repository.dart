import 'package:flutter/material.dart';
import '../../domain/models/preferencia_tema.dart';
import '../../utils/result.dart';
import '../services/preferencias_storage.dart';

class TemaRepository extends ChangeNotifier {
  TemaRepository(this.storage) {
    final valor = storage.prefs.getString('tema');
    preferencia =
        PreferenciaTema.values.where((p) => p.name == valor).firstOrNull ??
        PreferenciaTema.sistema;
  }
  final PreferenciasStorage storage;
  late PreferenciaTema preferencia;
  ThemeMode get modo => switch (preferencia) {
    PreferenciaTema.claro => ThemeMode.light,
    PreferenciaTema.escuro => ThemeMode.dark,
    PreferenciaTema.sistema => ThemeMode.system,
  };
  Future<Result<void>> alterar(PreferenciaTema valor) => tentar(() async {
    if (!await storage.prefs.setString('tema', valor.name))
      throw StateError('Não foi possível salvar o tema.');
    preferencia = valor;
    notifyListeners();
  });
}
