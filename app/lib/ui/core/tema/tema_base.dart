import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'cores.dart';

ThemeData criarTema({
  required Brightness brilho,
  required Color fundo,
  required Color card,
  required Color texto,
  required Color secundario,
  required Color linha,
  required CoresRumo cores,
}) {
  final escuro = brilho == Brightness.dark;
  final scheme = ColorScheme.fromSeed(seedColor: cores.navy, brightness: brilho)
      .copyWith(
        primary: escuro ? texto : cores.navy,
        onPrimary: escuro ? fundo : cores.sobreNavy,
        secondary: cores.amber,
        onSecondary: cores.sobreAmber,
        surface: card,
        onSurface: texto,
        onSurfaceVariant: secundario,
        outline: linha,
        error: cores.saida,
      );
  final base = ThemeData(
    useMaterial3: true,
    brightness: brilho,
    colorScheme: scheme,
  );
  return base.copyWith(
    scaffoldBackgroundColor: fundo,
    textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme),
    extensions: [cores],
    appBarTheme: AppBarTheme(
      backgroundColor: fundo,
      foregroundColor: texto,
      centerTitle: false,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: linha),
      ),
      contentPadding: const EdgeInsets.all(16),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: cores.amber,
      foregroundColor: cores.sobreAmber,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: card,
      indicatorColor: cores.amber.withValues(alpha: .2),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: card,
      showDragHandle: true,
    ),
  );
}
