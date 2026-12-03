import 'package:flutter/material.dart';

/// Colour tokens ported from the Figma "What Now." design
/// (`Emergency Preparedness App - FIGMA design/src/components/what-now/what-now.css`).
class AppColors {
  AppColors._();

  // "Prepare" palette (default / light)
  static const paper = Color(0xFFF0ECE6);
  static const panel = Color(0xFFFFFAF2);
  static const ink = Color(0xFF251831);
  static const muted = Color(0xFF615368);
  static const line = Color(0xFFE4D9E4);
  static const accent = Color(0xFF672DDD);
  static const accentDark = Color(0xFF5020AE);
  static const lavender = Color(0xFFEFE4FF);
  static const lavenderLine = Color(0xFFD9C7FB);
  static const lime = Color(0xFFDCFF80);

  // "Crisis" palette — warm brown/cream, used for alert/plan/offline-pack screens.
  static const crisisBg = Color(0xFF2E201A);
  static const crisisPanel = Color(0xFF412D24);
  static const crisisInk = Color(0xFFFFF7EE);
  static const crisisMuted = Color(0xFFEDD8C6);
  static const crisisLine = Color(0xFF78594A);
  static const crisisAccent = Color(0xFFF2CC9A);
  static const crisisLavender = Color(0xFF50382C);

  static const alertWarm = Color(0xFFFFF0DF);
  static const alertInk = Color(0xFF813D24);

  static const coral = Color(0xFFFF6B5B);
  static const teal = Color(0xFF14B8A6);
  static const sunny = Color(0xFFFFC94D);
  static const sky = Color(0xFFE6F4FF);
}
