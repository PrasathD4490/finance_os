import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Per-module colour personality — colourful but still FinanceOS.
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
    accent: AppColors.inkSoft,
    wash: Color(0xFFE7F0FA),
    washDeep: Color(0xFFF5F7FA),
    darkWash: Color(0xFF0C1C2E),
  );

  static const loans = FosTone(
    accent: AppColors.coral,
    wash: Color(0xFFF9EDEA),
    washDeep: Color(0xFFFDF6F4),
    darkWash: Color(0xFF1C1214),
  );

  static const emi = FosTone(
    accent: AppColors.brassDeep,
    wash: Color(0xFFF6F0E6),
    washDeep: Color(0xFFFAF7F1),
    darkWash: Color(0xFF1A1610),
  );

  static const stocks = FosTone(
    accent: AppColors.mint,
    wash: Color(0xFFE6F3EE),
    washDeep: Color(0xFFF2F9F6),
    darkWash: Color(0xFF0C1A16),
  );

  static const profile = FosTone(
    accent: AppColors.ink,
    wash: Color(0xFFE9EEF4),
    washDeep: Color(0xFFF7F5F1),
    darkWash: Color(0xFF101820),
  );

  static const khata = FosTone(
    accent: Color(0xFF1F6F6A),
    wash: Color(0xFFE4F2F1),
    washDeep: Color(0xFFF3FAF9),
    darkWash: Color(0xFF0D1A19),
  );

  static const cash = FosTone(
    accent: AppColors.brass,
    wash: Color(0xFFF4EDE3),
    washDeep: Color(0xFFFAF6F0),
    darkWash: Color(0xFF18140E),
  );
}
