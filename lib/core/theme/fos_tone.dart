import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Per-module washes for atmospheric backgrounds (navy / sand family).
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
    wash: Color(0xFFE9E2D6),
    washDeep: Color(0xFFF5F0E8),
    darkWash: Color(0xFF0C1828),
  );

  static const loans = FosTone(
    accent: AppColors.coral,
    wash: Color(0xFFF0E4DE),
    washDeep: Color(0xFFF7F0EC),
    darkWash: Color(0xFF1A1210),
  );

  static const emi = FosTone(
    accent: AppColors.brassDeep,
    wash: Color(0xFFEDE4D4),
    washDeep: Color(0xFFF6F1E7),
    darkWash: Color(0xFF16120C),
  );

  static const stocks = FosTone(
    accent: AppColors.mint,
    wash: Color(0xFFE0E8E4),
    washDeep: Color(0xFFEEF3F0),
    darkWash: Color(0xFF0C1A16),
  );

  static const profile = FosTone(
    accent: AppColors.inkSoft,
    wash: Color(0xFFE2E6EB),
    washDeep: Color(0xFFEFF2F5),
    darkWash: Color(0xFF0E1622),
  );

  static const khata = FosTone(
    accent: Color(0xFF2F6F6A),
    wash: Color(0xFFE0E9E6),
    washDeep: Color(0xFFEEF4F2),
    darkWash: Color(0xFF0C1816),
  );

  static const cash = FosTone(
    accent: AppColors.brass,
    wash: Color(0xFFEBE3D4),
    washDeep: Color(0xFFF5F0E6),
    darkWash: Color(0xFF16120C),
  );
}
