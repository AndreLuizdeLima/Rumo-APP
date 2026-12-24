enum PreferenciaTema {
  claro,
  escuro,
  sistema;

  String get rotulo => switch (this) {
    claro => 'Claro',
    escuro => 'Escuro',
    sistema => 'Sistema',
  };
}
