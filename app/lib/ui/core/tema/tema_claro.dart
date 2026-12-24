import 'package:flutter/material.dart';
import 'cores.dart';
import 'tema_base.dart';

ThemeData temaClaro() => criarTema(
  brilho: Brightness.light,
  fundo: const Color(0xFFF8FAFC),
  card: const Color(0xFFFFFFFF),
  texto: const Color(0xFF0F172A),
  secundario: const Color(0xFF64748B),
  linha: const Color(0xFFE2E8F0),
  cores: const CoresRumo(
    entrada: Color(0xFF15803D),
    saida: Color(0xFFDC2626),
    navy: Color(0xFF1E293B),
    amber: Color(0xFFF59E0B),
    sobreNavy: Color(0xFFFFFFFF),
    sobreAmber: Color(0xFF0F172A),
  ),
);
