import 'package:flutter/material.dart';

/// Tokens semânticos de cor do DinFlow.
///
/// Mesmos valores de `src/index.css` do site; ao mudar lá, mude aqui também.
class AppColors {
  const AppColors._();

  // Marca
  static const Color primary = Color(0xFF0B7456);
  static const Color primaryLight = Color(0xFF259374);
  static const Color primaryDark = Color(0xFF075440);

  // Destaque do tema escuro: o mesmo verde do site.
  static const Color mint = Color(0xFF33C192);
  static const Color mintDark = Color(0xFF144336);
  static const Color onMint = Color(0xFF091512);

  // Semânticas (iguais em ambos os temas)
  static const Color success = Color(0xFF0B7456);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFBE272C);
  static const Color income = Color(0xFF10B981);
  static const Color expense = Color(0xFFEF4444);
  static const Color balance = Color(0xFF3B82F6);

  // Cores auxiliares usadas nos gráficos / cards do dashboard
  static const Color emerald = Color(0xFF10B981);
  static const Color red = Color(0xFFEF4444);
  static const Color blue = Color(0xFF3B82F6);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color orange = Color(0xFFF97316);
  static const Color amber = Color(0xFFF59E0B);

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: Colors.white,
    primaryContainer: primaryLight,
    onPrimaryContainer: Colors.white,
    secondary: Color(0xFFEBF0EE),
    onSecondary: Color(0xFF16221F),
    secondaryContainer: Color(0xFFEBF0EE),
    onSecondaryContainer: Color(0xFF16221F),
    tertiary: primary,
    onTertiary: Colors.white,
    error: danger,
    onError: Colors.white,
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF16221F),
    surfaceContainerHighest: Color(0xFFEBF0EE),
    onSurfaceVariant: Color(0xFF596965),
    outline: Color(0xFFDAE2DF),
    outlineVariant: Color(0xFFDAE2DF),
    shadow: Color(0x1A000000),
    scrim: Color(0x80000000),
    inverseSurface: Color(0xFF16221F),
    onInverseSurface: Color(0xFFF9FAFB),
    inversePrimary: primaryLight,
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: mint,
    onPrimary: onMint,
    primaryContainer: mintDark,
    onPrimaryContainer: mint,
    secondary: Color(0xFF18201E),
    onSecondary: Color(0xFFF9FAFB),
    secondaryContainer: Color(0xFF293230),
    onSecondaryContainer: Color(0xFFF9FAFB),
    tertiary: mint,
    onTertiary: onMint,
    error: Color(0xFFE45D58),
    onError: Color(0xFF3A0D0A),
    surface: Color(0xFF18201E),
    onSurface: Color(0xFFF9FAFB),
    surfaceContainerHighest: Color(0xFF293230),
    onSurfaceVariant: Color(0xFF9CA3AF),
    outline: Color(0xFF2E3836),
    outlineVariant: Color(0xFF2E3836),
    shadow: Color(0x40000000),
    scrim: Color(0x80000000),
    inverseSurface: Color(0xFFF9FAFB),
    onInverseSurface: Color(0xFF0F1513),
    inversePrimary: mintDark,
  );

  // Fundo das telas (o `background` do web é distinto do `card`)
  static const Color lightBackground = Color(0xFFF6F8F7);
  static const Color darkBackground = Color(0xFF0F1513);
}
