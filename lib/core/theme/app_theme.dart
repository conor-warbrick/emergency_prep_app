import 'package:flutter/material.dart';

class AppTheme {
  static const Color seed = Color(0xFF1B5E20);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        appBarTheme: const AppBarTheme(centerTitle: true),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: seed,
        ),
      );
}
