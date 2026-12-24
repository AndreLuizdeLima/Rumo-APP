class Dinheiro implements Comparable<Dinheiro> {
  const Dinheiro(this.centavos);
  final int centavos;
  static const zero = Dinheiro(0);
  factory Dinheiro.decimal(String valor) {
    if (!RegExp(r'^-?\d{1,17}(\.\d{1,2})?$').hasMatch(valor)) {
      throw const FormatException('Valor inválido.');
    }
    final negativo = valor.startsWith('-');
    final partes = valor.replaceFirst('-', '').split('.');
    final fracao = partes.length == 1 ? '00' : partes[1].padRight(2, '0');
    return _exato(
      (BigInt.parse(partes[0]) * BigInt.from(100) + BigInt.parse(fracao)) *
          BigInt.from(negativo ? -1 : 1),
    );
  }
  factory Dinheiro.digitado(String texto) {
    final valor = texto.trim().replaceAll('R\$', '').trim();
    if (!RegExp(
      r'^\d{1,17}(,\d{1,2})?$|^\d{1,3}(\.\d{3})+(,\d{1,2})?$',
    ).hasMatch(valor)) {
      throw const FormatException('Informe um valor com até 2 casas decimais.');
    }
    return Dinheiro.decimal(valor.replaceAll('.', '').replaceAll(',', '.'));
  }
  String get decimal {
    final absoluto = centavos.abs();
    return '${centavos < 0 ? '-' : ''}${absoluto ~/ 100}.${(absoluto % 100).toString().padLeft(2, '0')}';
  }

  String get entrada => decimal.replaceAll('.', ',');
  String get formatado {
    final partes = decimal.replaceFirst('-', '').split('.');
    final inteiro = partes[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]}.',
    );
    return '${centavos < 0 ? '-' : ''}R\$ $inteiro,${partes[1]}';
  }

  static Dinheiro _exato(BigInt valor) {
    if (valor.abs() > BigInt.parse('9223372036854775807')) {
      throw const FormatException(
        'Valor acima do limite suportado no aplicativo.',
      );
    }
    return Dinheiro(valor.toInt());
  }

  Dinheiro operator +(Dinheiro outro) =>
      _exato(BigInt.from(centavos) + BigInt.from(outro.centavos));
  Dinheiro operator -(Dinheiro outro) =>
      _exato(BigInt.from(centavos) - BigInt.from(outro.centavos));
  @override
  int compareTo(Dinheiro outro) => centavos.compareTo(outro.centavos);
}
