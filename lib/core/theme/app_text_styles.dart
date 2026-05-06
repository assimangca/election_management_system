import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle spaceGrotesk({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.textPrimary,
    double? letterSpacing,
  }) =>
      GoogleFonts.spaceGrotesk(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
      );

  static TextStyle jakarta({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.textPrimary,
    double? letterSpacing,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
      );

  static final heroH1 = spaceGrotesk(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white);
  static final sectionTitle = spaceGrotesk(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.navy);
  static final logoText = spaceGrotesk(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white);
  static final logoSubText = jakarta(fontSize: 10, fontWeight: FontWeight.w400, color: AppColors.white60);
  static final topbarTitle = spaceGrotesk(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.navy);
  static final topbarSub = jakarta(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textMuted);
  static final statNumber = spaceGrotesk(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.navy);
  static final statLabel = jakarta(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted, letterSpacing: 0.05);
  static final statDelta = jakarta(fontSize: 11, fontWeight: FontWeight.w600);
  static final tableHeader = jakarta(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.05);
  static final tableCell = jakarta(fontSize: 13, color: AppColors.textPrimary);
  static final tableCellBold = jakarta(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary);
  static final tableCellMuted = jakarta(fontSize: 11, color: AppColors.textMuted);
  static final navItem = jakarta(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.white60);
  static final navItemActive = jakarta(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.orangeLight);
  static final bodyMd = jakarta(fontSize: 14);
  static final bodySm = jakarta(fontSize: 12, color: AppColors.textMuted);
  static final badge = jakarta(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.02);
  static final formLabel = jakarta(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.navy, letterSpacing: 0.02);
  static final authTitle = spaceGrotesk(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.navy);
  static final authSub = jakarta(fontSize: 13, color: AppColors.textMuted);
  static final heroBadge = jakarta(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.orangeLight, letterSpacing: 0.05);
  static final heroSub = jakarta(fontSize: 16, color: AppColors.white60);
}