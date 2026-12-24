import 'package:flutter/material.dart';

@immutable
class CoresRumo extends ThemeExtension<CoresRumo> {
  const CoresRumo({
    required this.entrada,
    required this.saida,
    required this.navy,
    required this.amber,
    required this.sobreNavy,
    required this.sobreAmber,
  });
  final Color entrada, saida, navy, amber, sobreNavy, sobreAmber;
  @override
  CoresRumo copyWith({
    Color? entrada,
    Color? saida,
    Color? navy,
    Color? amber,
    Color? sobreNavy,
    Color? sobreAmber,
  }) => CoresRumo(
    entrada: entrada ?? this.entrada,
    saida: saida ?? this.saida,
    navy: navy ?? this.navy,
    amber: amber ?? this.amber,
    sobreNavy: sobreNavy ?? this.sobreNavy,
    sobreAmber: sobreAmber ?? this.sobreAmber,
  );
  @override
  CoresRumo lerp(covariant CoresRumo? other, double t) => other == null
      ? this
      : CoresRumo(
          entrada: Color.lerp(entrada, other.entrada, t)!,
          saida: Color.lerp(saida, other.saida, t)!,
          navy: Color.lerp(navy, other.navy, t)!,
          amber: Color.lerp(amber, other.amber, t)!,
          sobreNavy: Color.lerp(sobreNavy, other.sobreNavy, t)!,
          sobreAmber: Color.lerp(sobreAmber, other.sobreAmber, t)!,
        );
}

extension TemaRumo on BuildContext {
  CoresRumo get cores => Theme.of(this).extension<CoresRumo>()!;
}
