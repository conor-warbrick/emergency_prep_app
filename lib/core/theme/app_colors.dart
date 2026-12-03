import 'package:flutter/material.dart';

/// Colour tokens ported from `readytogether/src/index.css`.
class AppColors {
  AppColors._();

  static const paper = Color(0xFFF7F6F1);
  static const panel = Color(0xFFFFFEFB);
  static const ink = Color(0xFF201E2B);
  static const muted = Color(0xFF615C68);
  static const line = Color(0xFFE0DCD5);
  static const accent = Color(0xFF5039D8);
  static const accentDark = Color(0xFF3D29BC);
  static const lavender = Color(0xFFEEEAFD);
  static const lavenderLine = Color(0xFFDCD4F7);
  static const lime = Color(0xFFDFFC91);
  static const planHero = Color(0xFF4330BC);
  static const alertWarm = Color(0xFFFFF0DF);
  static const alertInk = Color(0xFF813D24);

  static const coral = Color(0xFFFF6B5B);
  static const teal = Color(0xFF14B8A6);
  static const sunny = Color(0xFFFFC94D);
  static const sky = Color(0xFFE6F4FF);

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, planHero],
  );
}
