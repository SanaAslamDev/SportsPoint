import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const red = Color(0xFF8E2B1A);
  static const green = Color(0xFF2F6B2A);
  static const darkGreen = Color(0xFF14401F);
  static const cream = Color(0xFFFBF8EC);
  static const yellow = Color(0xFFFFD84D);
}

// Bold heading style
TextStyle heading(double size, {Color color = AppColors.darkGreen}) {
  return GoogleFonts.outfit(
    fontSize: size,
    fontWeight: FontWeight.w800,
    color: color,
    height: 1.1,
  );
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.red,
      primary: AppColors.red,
      secondary: AppColors.green,
    ),
    textTheme: GoogleFonts.figtreeTextTheme(),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.red,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.red,
        disabledForegroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: GoogleFonts.figtree(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
  );
}