class StockCalculator {
  static double averagePrice({
    required double totalInvestment,
    required int totalShares,
  }) {
    if (totalShares == 0) return 0;

    return totalInvestment / totalShares;
  }

  static double profit({
    required double currentValue,
    required double investedAmount,
  }) {
    return currentValue - investedAmount;
  }
}