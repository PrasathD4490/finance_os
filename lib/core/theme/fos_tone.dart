import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Per-module washes for atmospheric backgrounds.
class FosTone {
  final Color accent;
  final Color wash;
  final Color washDeep;
  final Color darkWash;

  const FosTone({
    required this.accent,
    required this.wash,
    required this.washDeep,
    required this.darkWash,
  });

  static const home = FosTone(
    accent: AppColors.brass,
    wash: Color(0xFFDCEEE6),
    washDeep: Color(0xFFEEF6F1),
    darkWash: Color(0xFF0A1F18),
  );

  static const loans = FosTone(
    accent: AppColors.coral,
    wash: Color(0xFFF3E4E0),
    washDeep: Color(0xFFF9F0ED),
    darkWash: Color(0xFF1A100E),
  );

  static const emi = FosTone(
    accent: AppColors.brassDeep,
    wash: Color(0xFFEFE6D8),
    washDeep: Color(0xFFF7F2E9),
    darkWash: Color(0xFF17140E),
  );

  static const stocks = FosTone(
    accent: AppColors.mint,
    wash: Color(0xFFD8EFE6),
    washDeep: Color(0xFFECF7F2),
    darkWash: Color(0xFF0A1A15),
  );

  static const profile = FosTone(
    accent: AppColors.inkSoft,
    wash: Color(0xFFD9E8E1),
    washDeep: Color(0xFFECF3EF),
    darkWash: Color(0xFF0C1814),
  );

  static const khata = FosTone(
    accent: Color(0xFF1F7A6E),
    wash: Color(0xFFD8EFEC),
    washDeep: Color(0xFFECF7F5),
    darkWash: Color(0xFF0B1917),
  );

  static const cash = FosTone(
    accent: AppColors.brass,
    wash: Color(0xFFEBE3D4),
    washDeep: Color(0xFFF5F0E6),
    darkWash: Color(0xFF16120C),
  );
}
