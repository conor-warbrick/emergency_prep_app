import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Theme ported from the Figma "What Now." design (`what-now.css`): paper
/// background, ink text, accent purple actions, Space Grotesk display /
/// DM Sans body / IBM Plex Mono mono-kicker labels. A warm "crisis" variant
/// mirrors Figma's dark incident theme for the alert/plan/offline-pack flow.
class AppTheme {
  AppTheme._();

  static TextStyle get display => GoogleFonts.spaceGrotesk(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.9,
        color: AppColors.ink,
      );

  static TextStyle get body => GoogleFonts.dmSans(color: AppColors.ink);

  static TextStyle get mono => GoogleFonts.ibmPlexMono(
        fontWeight: FontWeight.w500,
        letterSpacing: 1.2,
        color: AppColors.accentDark,
      );

  static ThemeData get light => _build(
        bg: AppColors.paper,
        panel: AppColors.panel,
        ink: AppColors.ink,
        muted: AppColors.muted,
        line: AppColors.line,
        accent: AppColors.accent,
      );

  static ThemeData get crisis => _build(
        bg: AppColors.crisisBg,
        panel: AppColors.crisisPanel,
        ink: AppColors.crisisInk,
        muted: AppColors.crisisMuted,
        line: AppColors.crisisLine,
        accent: AppColors.crisisAccent,
      );

  static ThemeData _build({
    required Color bg,
    required Color panel,
    required Color ink,
    required Color muted,
    required Color line,
    required Color accent,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        primary: accent,
        surface: bg,
      ),
      scaffoldBackgroundColor: bg,
      fontFamily: GoogleFonts.dmSans().fontFamily,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink).copyWith(
            headlineMedium: display.copyWith(fontSize: 26, color: ink),
            headlineSmall: display.copyWith(fontSize: 21, color: ink),
            titleLarge: display.copyWith(fontSize: 18, color: ink),
            bodyMedium: body.copyWith(fontSize: 14, color: muted),
            labelSmall: mono.copyWith(fontSize: 11, color: accent),
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: ink,
        centerTitle: false,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: panel,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: line),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: accent),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: panel,
          minimumSize: const Size.fromHeight(45),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: panel,
        hintStyle: body.copyWith(color: muted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: BorderSide(color: accent, width: 2),
        ),
      ),
      dividerTheme: DividerThemeData(color: line, thickness: 1),
    );
  }
}
