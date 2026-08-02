class NetWorthCalculator {
  static double calculate({
    required double assets,
    required double liabilities,
  }) {
    return assets - liabilities;
  }
}