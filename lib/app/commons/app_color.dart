
import 'package:flutter/material.dart';

/// Zevora app colors — dusty rose / burgundy palette.
class AppColor {
  // ── Core palette ──────────────────────────────────────────────

  static const Color background = Color(0xFFD0C2C2);
  static const Color surface = Color(0xFFF3EEF0);
  static const Color card = Color(0xFFEEE6E7);

  static const Color primary = Color(0xFF50282A);
  static const Color secondary = Color(0xFF955B4B);

  static const Color heading = Color(0xFF1E140E);
  static const Color border = Color(0xFFD4CFCE);
  static const Color dustyRose = Color(0xFFC4AEB0);
  static const Color black = Color(0xFF0F0F10);

  // ── Icon Colors ───────────────────────────────────────────────

  static const Color iconPrimary = Color(0xFF50282A);
  static const Color iconSecondary = Color(0xFF955B4B);
  static const Color iconLight = Color(0xFFF3EEF0);
  static const Color iconDisabled = Color(0xFFC4AEB0);
  static const Color iconOnPrimary = Color(0xFFF3EEF0);

  // ── Semantic aliases (old names preserved) ───────────────────

  // Dark brand — AppBars, buttons, dark surfaces
  static const Color navy = primary;

  // Light burgundy shade
  static const Color navyLight = Color(0xFF6B3A3C);

  // Accent — CTAs, highlights, selected states
  static const Color gold = secondary;

  // Light accent — icons on dark, soft highlights
  static const Color goldLight = dustyRose;

  // Dark accent — borders, secondary text accents
  static const Color goldDark = Color(0xFF7A4638);

  // Page / scaffold background
  static const Color cream = surface;

  // Brand gradient — primary → secondary
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [secondary, primary],
  );

  // ── Classic Gold names mapped to new palette ──────────────────

  static const Color classicGold = secondary;
  static const Color classicGoldLight = dustyRose;
  static const Color classicGoldDark = Color(0xFF7A4638);
  static const Color classicNavy = primary;

  static const LinearGradient classicGoldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [dustyRose, primary],
  );
}
