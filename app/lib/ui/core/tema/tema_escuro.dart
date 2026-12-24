import 'package:flutter/material.dart';
import 'cores.dart';
import 'tema_base.dart';

ThemeData temaEscuro() => criarTema(
  brilho: Brightness.dark,
  fundo: const Color(0xFF0B1120),
  card: const Color(0xFF162033),
  texto: const Color(0xFFE2E8F0),
  secundario: const Color(0xFF94A3B8),
  linha: const Color(0xFF2B3A52),
  cores: const CoresRumo(
    entrada: Color(0xFF4ADE80),
    saida: Color(0xFFF87171),
    navy: Color(0xFF162033),
    amber: Color(0xFFF59E0B),
    sobreNavy: Color(0xFFF8FAFC),
    sobreAmber: Color(0xFF0F172A),
  ),
);
