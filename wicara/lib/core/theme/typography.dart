import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle heading = GoogleFonts.nunito(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.text,
    height: 1.2,
  );

  static TextStyle subheading = GoogleFonts.nunito(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
    height: 1.3,
  );

  static TextStyle body = GoogleFonts.nunito(
    fontSize: 18,
    fontWeight: FontWeight.normal,
    color: AppColors.text,
    height: 1.4,
  );

  static TextStyle bodyMuted = GoogleFonts.nunito(
    fontSize: 18,
    fontWeight: FontWeight.normal,
    color: AppColors.textMuted,
    height: 1.4,
  );

  static TextStyle button = GoogleFonts.nunito(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    color: AppColors.text,
    height: 1.2,
  );

  static TextStyle buttonOnPrimary = GoogleFonts.nunito(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    color: AppColors.text,
    height: 1.2,
  );

  static TextStyle giantSyllable = GoogleFonts.nunito(
    fontSize: 96,
    fontWeight: FontWeight.w900,
    color: AppColors.primary,
    height: 1.0,
  );

  static TextStyle handoffText = GoogleFonts.nunito(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
    height: 1.5,
  );

  static TextStyle caption = GoogleFonts.nunito(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.textMuted,
    height: 1.3,
  );
}
