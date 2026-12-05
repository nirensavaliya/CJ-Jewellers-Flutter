import 'package:flutter/material.dart';

/// App colors — logo magenta / blush palette.
class AppColor {
  // ── Core palette ──────────────────────────────────────────────

  static const Color background = Color(0xFFFCF5F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFF0F7);

  static const Color primary = Color(0xFFC4006F);   // deep magenta
  static const Color secondary = Color(0xFFEC008C); // logo pink

  static const Color heading = Color(0xFF2B0F1F);
  static const Color border = Color(0xFFF0DCE7);
  static const Color dustyRose = Color(0xFFF8B8DA); // soft pink
  static const Color black = Color(0xFF0F0F10);

  // ── Icon Colors ───────────────────────────────────────────────

  static const Color iconPrimary = primary;
  static const Color iconSecondary = secondary;
  static const Color iconLight = Color(0xFFFFFFFF);
  static const Color iconDisabled = Color(0xFFD9BFCD);
  static const Color iconOnPrimary = Color(0xFFFFFFFF);

  // ── Semantic aliases (old names preserved) ───────────────────

  static const Color navy = primary;
  static const Color navyLight = Color(0xFFD6157F);

  static const Color gold = secondary;
  static const Color goldLight = dustyRose;
  static const Color goldDark = Color(0xFF9E0059);

  static const Color cream = surface;

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [secondary, primary],
  );

  // ── Classic Gold names mapped to new palette ──────────────────

  static const Color classicGold = secondary;
  static const Color classicGoldLight = dustyRose;
  static const Color classicGoldDark = goldDark;
  static const Color classicNavy = primary;

  static const LinearGradient classicGoldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [secondary, goldDark],
  );
}