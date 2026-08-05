import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static TextTheme textTheme({required bool dark}) {
    final base = dark ? Colors.white : AppColors.ink;
    final muted = dark ? AppColors.darkMuted : AppColors.muted;

    final display = GoogleFonts.fraunces(
      color: base,
      fontWeight: FontWeight.w600,
      letterSpacing: -1.1,
      height: 1.05,
    );
    final body = GoogleFonts.sora(
      color: base,
      fontWeight: FontWeight.w500,
      height: 1.4,
      letterSpacing: -0.2,
    );

    return TextTheme(
      displayLarge: display.copyWith(fontSize: 44),
      displayMedium: display.copyWith(fontSize: 36),
      displaySmall: display.copyWith(fontSize: 30),
      headlineLarge: display.copyWith(fontSize: 28),
      headlineMedium: display.copyWith(fontSize: 24),
      headlineSmall: display.copyWith(fontSize: 22),
      titleLarge: body.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
      titleMedium: body.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
      titleSmall: body.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
      bodyLarge: body.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
      bodyMedium: body.copyWith(fontSize: 14, color: muted),
      bodySmall: body.copyWith(fontSize: 12, color: muted),
      labelLarge: body.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
      labelMedium: body.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
      labelSmall: body.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
      ),
    );
  }
}
