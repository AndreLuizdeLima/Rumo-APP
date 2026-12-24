class Usuario {
  const Usuario({required this.id, required this.nome, required this.email});
  final String id, nome, email;
  String get iniciais => nome
      .trim()
      .split(RegExp(r'\s+'))
      .take(2)
      .map((s) => s.isEmpty ? '' : s[0])
      .join()
      .toUpperCase();
}
