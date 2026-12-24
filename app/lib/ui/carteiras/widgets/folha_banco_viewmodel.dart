import 'package:flutter/foundation.dart';

class FolhaBancoViewModel extends ChangeNotifier {
  String busca = '';
  static const bancos = [
    ('001', 'Banco do Brasil'),
    ('033', 'Santander'),
    ('077', 'Inter'),
    ('104', 'Caixa'),
    ('208', 'BTG Pactual'),
    ('237', 'Bradesco'),
    ('260', 'Nubank'),
    ('290', 'PagBank'),
    ('323', 'Mercado Pago'),
    ('336', 'C6 Bank'),
    ('341', 'Itaú'),
    ('380', 'PicPay'),
    ('748', 'Sicredi'),
    ('756', 'Sicoob'),
  ];

  Iterable<(String, String)> get filtrados => bancos.where(
    (b) =>
        b.$1.contains(busca) ||
        b.$2.toLowerCase().contains(busca.toLowerCase()),
  );

  void pesquisar(String valor) {
    busca = valor.trim();
    notifyListeners();
  }
}
