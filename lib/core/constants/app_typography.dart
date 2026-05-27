import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  // ─── Display / Editorial ─── Cormorant Garamond ───

  /// Logo monogram — very large, light, wide-tracked
  static TextStyle monogram = GoogleFonts.cormorantGaramond(
    fontSize: 72,
    fontWeight: FontWeight.w300,
    letterSpacing: 20.0,
    color: AppColors.softWhite,
    height: 1.0,
  );

  /// Brand wordmark — all-caps, editorial feel
  static TextStyle wordmark = GoogleFonts.cormorantGaramond(
    fontSize: 20,
    fontWeight: FontWeight.w300,
    letterSpacing: 14.0,
    color: AppColors.softWhite,
    height: 1.0,
  );

  /// Display heading — editorial, fashion-forward
  static TextStyle display = GoogleFonts.cormorantGaramond(
    fontSize: 36,
    fontWeight: FontWeight.w300,
    letterSpacing: 2.0,
    color: AppColors.matteBlack,
  );

  /// Section heading
  static TextStyle heading = GoogleFonts.cormorantGaramond(
    fontSize: 26,
    fontWeight: FontWeight.w400,
    letterSpacing: 1.5,
    color: AppColors.matteBlack,
  );

  // ─── UI / Body ─── Manrope ───

  /// Body copy
  static TextStyle body = GoogleFonts.manrope(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.charcoal,
  );

  /// Small label — uppercase, tracked
  static TextStyle label = GoogleFonts.manrope(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.8,
    color: AppColors.mutedNeutral,
  );

  /// Tagline — small, muted, editorial caption feel
  static TextStyle tagline = GoogleFonts.manrope(
    fontSize: 10,
    fontWeight: FontWeight.w400,
    letterSpacing: 3.0,
    color: AppColors.mutedNeutral,
    height: 1.0,
  );

  /// Button text
  static TextStyle button = GoogleFonts.manrope(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    letterSpacing: 2.0,
    color: AppColors.softWhite,
  );
}
