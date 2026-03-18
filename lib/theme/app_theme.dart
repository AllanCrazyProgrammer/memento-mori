import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // ── Vaporwave palette ──
  static const _void = Color(0xFF0D0221);        // deep void purple-black
  static const _deepPurple = Color(0xFF150535);   // card bg
  static const _midPurple = Color(0xFF2B1055);    // surface container
  static const _hotPink = Color(0xFFFF2975);      // primary accent
  static const _neonPink = Color(0xFFFF6EC7);     // tertiary / highlights
  static const _cyan = Color(0xFF00F0FF);         // secondary accent
  static const _lavender = Color(0xFFE0AAFF);     // on-surface text
  static const _softWhite = Color(0xFFF0E6FF);    // bright text
  static const _mutedLav = Color(0xFF9D7EC7);     // muted/secondary text
  static const _gridLine = Color(0xFF3B1E6D);     // borders / dividers

  // ── Light variant ──
  static const _lightBg = Color(0xFFF5EEFF);
  static const _lightCard = Color(0xFFFFFFFF);
  static const _lightBorder = Color(0xFFDFC8F7);
  static const _lightText = Color(0xFF1A0536);
  static const _lightMuted = Color(0xFF7B5EA7);

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      surface: _void,
      onSurface: _lavender,
      primary: _hotPink,
      onPrimary: _softWhite,
      secondary: _mutedLav,
      onSecondary: _softWhite,
      tertiary: _cyan,
      error: Color(0xFFFF4D6D),
      surfaceContainerHighest: _gridLine,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _void,
      textTheme: GoogleFonts.rajdhaniTextTheme(
        ThemeData.dark().textTheme,
      ).apply(bodyColor: _lavender, displayColor: _lavender),
      appBarTheme: AppBarTheme(
        backgroundColor: _void,
        foregroundColor: _neonPink,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.orbitron(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: _neonPink,
          letterSpacing: 4,
        ),
      ),
      cardTheme: CardThemeData(
        color: _deepPurple,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: _hotPink.withValues(alpha: 0.3), width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _deepPurple,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _gridLine),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _gridLine),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _cyan, width: 1.5),
        ),
        hintStyle: TextStyle(color: _mutedLav.withValues(alpha: 0.6)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _hotPink,
          foregroundColor: _softWhite,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.rajdhani(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: _cyan),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return _cyan;
          return _mutedLav;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return _cyan.withValues(alpha: 0.3);
          }
          return _gridLine;
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: _midPurple,
        labelStyle: const TextStyle(color: _lavender, fontSize: 12),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      dividerTheme:
          const DividerThemeData(color: _gridLine, thickness: 0.5),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: _deepPurple,
        contentTextStyle: const TextStyle(color: _lavender),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: _deepPurple,
        titleTextStyle: GoogleFonts.orbitron(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: _neonPink,
        ),
      ),
      iconTheme: const IconThemeData(color: _neonPink),
      listTileTheme: const ListTileThemeData(
        iconColor: _neonPink,
      ),
    );
  }

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      surface: _lightBg,
      onSurface: _lightText,
      primary: _hotPink,
      onPrimary: _softWhite,
      secondary: _lightMuted,
      onSecondary: _lightText,
      tertiary: Color(0xFF7B2FBE),
      error: Color(0xFFD32F5A),
      surfaceContainerHighest: _lightBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _lightBg,
      textTheme: GoogleFonts.rajdhaniTextTheme(
        ThemeData.light().textTheme,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: _lightBg,
        foregroundColor: const Color(0xFF7B2FBE),
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.orbitron(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF7B2FBE),
          letterSpacing: 4,
        ),
      ),
      cardTheme: CardThemeData(
        color: _lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: _lightBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _lightCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _hotPink, width: 1.5),
        ),
        hintStyle: TextStyle(color: _lightMuted.withValues(alpha: 0.6)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _hotPink,
          foregroundColor: _softWhite,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.rajdhani(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: _lightBorder,
        labelStyle: const TextStyle(color: _lightText, fontSize: 12),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      dividerTheme:
          const DividerThemeData(color: _lightBorder, thickness: 0.5),
    );
  }
}
