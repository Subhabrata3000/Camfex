import 'package:flutter/material.dart';

class AppColors {
  // ── Light / White base ──
  static const background   = Color(0xFFF8F7FC);  // soft lavender-white
  static const surface      = Color(0xFFFFFFFF);   // pure white
  static const surfaceLight = Color(0xFFF0EEF6);   // light purple tint

  // ── Purple accent palette ──
  static const primary      = Color(0xFF7C3AED);   // vibrant purple
  static const primaryLight = Color(0xFFA78BFA);   // light purple
  static const primaryDark  = Color(0xFF5B21B6);   // deep purple

  // ── Kept semantic names for easy migration ──
  static const gold         = primary;
  static const goldLight    = primaryLight;
  static const goldDark     = primaryDark;

  // ── Text ──
  static const white        = Color(0xFF1A1625);   // deep purple-black (main text on white)
  static const grey         = Color(0xFF6B7280);   // neutral grey
  static const greyLight    = Color(0xFF9CA3AF);   // light grey

  // ── Utility ──
  static const divider      = Color(0xFFE5E1F0);   // light purple divider
  static const error        = Color(0xFFEF4444);
  static const success      = Color(0xFF22C55E);
  static const warning      = Color(0xFFF59E0B);   // amber for pending states
  static const cardBg       = Color(0xFFFFFFFF);   // white card

  // ── Vendor accent ──
  static const vendorAccent = Color(0xFF0EA5E9);   // sky blue for vendor differentiation
  static const vendorBg     = Color(0xFFF0F9FF);   // very light sky tint
}
