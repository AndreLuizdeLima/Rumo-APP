import 'package:shared_preferences/shared_preferences.dart';

class PreferenciasStorage {
  PreferenciasStorage(this.prefs);
  final SharedPreferences prefs;
  String? get ultimaCarteira => prefs.getString('ultima_carteira');
  Future<void> salvarCarteira(String id) async {
    await prefs.setString('ultima_carteira', id);
  }

  Future<void> limparUsuario() async {
    await prefs.remove('ultima_carteira');
  }
}
