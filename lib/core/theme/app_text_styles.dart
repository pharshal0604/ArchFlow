// lib/core/theme/app_text_styles.dart

import 'package:archflow/core/theme/app_color.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {
  AppTextStyles._();

  // ── Display / Screen Titles ───────────────────────────────────────────────
  static TextStyle screenTitle = GoogleFonts.spaceGrotesk(
    fontSize: 20,
    color: Colors.white,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
  );

  static TextStyle sectionHeader = GoogleFonts.spaceGrotesk(
    fontSize: 15,
    color: Colors.white,
    fontWeight: FontWeight.w700,
  );

  static TextStyle nodeName = GoogleFonts.spaceGrotesk(
    fontSize: 13,
    color: Colors.white,
    fontWeight: FontWeight.w600,
  );

  static TextStyle healthScore = GoogleFonts.spaceGrotesk(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    // color applied via .copyWith() at call site
  );

  // ── Body / Readable prose — DM Sans ──────────────────────────────────────
  static TextStyle bodyLarge = GoogleFonts.dmSans(
    fontSize: 13,
    color: AppColors.archTextSub,
    height: 1.65,
    fontWeight: FontWeight.w400,
  );

  static TextStyle bodyMedium = GoogleFonts.dmSans(
    fontSize: 12,
    color: AppColors.archTextSub,
    height: 1.6,
    fontWeight: FontWeight.w400,
  );

  static TextStyle bodyBold = GoogleFonts.dmSans(
    fontSize: 12,
    color: Colors.white,
    height: 1.5,
    fontWeight: FontWeight.w600,
  );

  // ── Mono / Badges / Labels — SpaceMono ───────────────────────────────────
  static TextStyle monoLabel = GoogleFonts.spaceMono(
    fontSize: 9,
    color: AppColors.archTextMuted,
    letterSpacing: 1.5,
  );

  static TextStyle monoLabelBold = GoogleFonts.spaceMono(
    fontSize: 9,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
    // color applied via .copyWith() at call site
  );

  static TextStyle monoSmall = GoogleFonts.spaceMono(
    fontSize: 9,
    letterSpacing: 1.0,
    // color applied via .copyWith() at call site
  );

  static TextStyle monoTiny = GoogleFonts.spaceMono(
    fontSize: 7,
    letterSpacing: 0.5,
    // color applied via .copyWith() at call site
  );

  static TextStyle monoStatus = GoogleFonts.spaceMono(
    fontSize: 8,
    letterSpacing: 0.8,
    // color applied via .copyWith() at call site
  );

  // ── Endpoints / Code ──────────────────────────────────────────────────────
  static TextStyle endpoint = GoogleFonts.spaceMono(
    fontSize: 11,
    color: AppColors.archTextSub,
  );

  // ── Status active label (app bar pulse row) ───────────────────────────────
  static TextStyle statusActive = GoogleFonts.spaceMono(
    fontSize: 10,
    color: AppColors.nodeGreen,
    letterSpacing: 1.5,
    fontWeight: FontWeight.w600,
  );
}
