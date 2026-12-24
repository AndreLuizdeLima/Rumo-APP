class Tipo {
  const Tipo({
    required this.id,
    required this.nome,
    required this.sentido,
    required this.atualizadoEm,
    this.arquivado = false,
    this.cor,
  });
  final String id, nome, sentido, atualizadoEm;
  final bool arquivado;
  final String? cor;
}
